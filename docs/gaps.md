# Pure-Blood ESP32-S3 port gaps

The kernel core is pure Blood and target-independent. Running tasks with
independent stacks and preemptive interrupts on ESP32-S3 needs capabilities
that Blood 0.0.23 does not expose without FFI/C/assembly. This file records the
exact gap and the minimal design needed in `/Users/jtally/blood/blood` so the
port can remain pure Blood.

## What exists today

- `esp32s3` bare-metal target in the `esp32s3-target` branch: ELF/staticlib/IR
  emission, linker script, 64 KiB heap, startup `_start`, C-ABI exports.
- `std.hw.mmio_read32`, `std.hw.mmio_write32`, `std.hw.mmio_fence` (volatile
  MMIO + fence), `std.sync` atomics/fences, `std.sync.park_u32`/wake, atomic
  address/load/store/CAS operations.
- No inline assembly, no arbitrary instruction emission, no special-register
  access, no interrupt/exception vector setup, no raw stack-pointer switch,
  no register save/restore, no privileged `rsil`/`wsr`/`rsr`/`rfe`/`retw`
  sequence, no way to declare an `IRAM_ATTR` function or interrupt entry, and
  no way to obtain/restore callee-saved register context from Blood.
- `std.tasks` is single-threaded inline on `esp32s3` (`width() == 1`); no
  native task/fiber context switch.

## Required port operations and why each is missing

1. **Interrupt mask/restore** (`portSET_INTERRUPT_MASK_FROM_ISR`,
   `portCLEAR_INTERRUPT_MASK_FROM_ISR`, critical nesting): needs reading/
   writing PS.INTLEVEL/EXCM (`rsil`, `rsr/wsr PS`). `std.sync` fences/atomics
   are not enough to disable interrupts on Xtensa.
2. **Interrupt entry/exit trampolines**: the Xtensa hardware vectors dispatch
   through ROM/IDF handlers. A pure-Blood port must install its own handlers
   or call into the existing IDF interrupt allocator; installing needs vector
   table/special registers and an interrupt entry that saves/restores all
   registers and uses `rfe`/`retw`/`rti`. A normal Blood function cannot be an
   interrupt handler because the compiler has no interrupt attribute and
   cannot return with the required instruction.
3. **Context switch**: save/restore the Xtensa windowed-ABI register window
   plus PS/PC/SP/THREADPTR/CPENABLE. Needs a compiler-provided context switch
   primitive (or emitted trampoline) that runs with interrupts masked at EXCM
   level, spills windows, swaps stacks, and restores the new task's frame.
   This is also needed for `vPortYield` from task context (`retw`/`call0`
   sequence) and for first-task startup (`_frxt_dispatch` equivalent).
4. **Per-task stack and TLS/coprocessor frame setup**: allocate a stack region
   and write the initial XtExcFrame/TLS/CPSA layout (registers a0/a1/pc/ps,
   argument registers, exit dispatcher address, THREADPTR). Blood can write
   bytes if it has a stable stack address and a way to set SP to that region;
   SP switching is part of the context-switch primitive. FPU (coprocessor 0)
   requires reading/writing `CPENABLE` and a per-task CPSA area.
5. **Tick timer setup**: CCOUNT/CCOMPARE or SYSTIMER alarm registers and
   interrupt enable are MMIO/special-register writes. MMIO is available;
   special registers (CCOUNT/CCOMPARE/INTERRUPT/INTENABLE) and interrupt
   allocation/enabling are not. A pure-Blood port can program the timer once
   register access + interrupt vector attachment exist.
6. **Cross-core yield**: reading core id (`getcoreid`) and writing the other
   core's interrupt/crosscore register. Core id needs a target intrinsic or
   memory-mapped identification; crosscore interrupt send needs addresses/
   sequence from ESP-IDF (pure MMIO once regs are known).
7. **Section placement**: interrupt/trampoline code and some state must stay
   in IRAM (no flash cache dependency during flash writes). Blood has no
   function/section attribute for IRAM placement.
8. **Atomics/spinlocks**: `std.sync.Atomic`/fence lower to LLVM atomics. On
   Xtensa, check LLVM emission uses `S32C1I`/interrupt disable where required
   for SMP; the critical-section mask is still needed around multi-field
   updates. Spinlock test behavior (owner, timeout) is kernel-level once
   atomic/interrupt primitives exist.

## Minimal compiler/stdlib proposal (no FFI, no user asm)

Add target-scoped Blood intrinsics or a sealed `std.port` module for
`esp32s3` (only compiled for that target), reviewed and tested in the Blood
repo:

- `std.port.interrupt_save() -> u32` / `interrupt_restore(u32)` (rsil PS
  save/restore, EXCM mask level).
- `std.port.core_id() -> u32` (getcoreid), `std.port.fence_sync()` (already
  available via std.sync).
- A context-switch/context-lifetime primitive, e.g.
  `context_create(entry: fn(u32) -> (), arg: u32, stack_size: u32) -> ContextId`,
  `context_switch(to: ContextId)`, `context_destroy(id)`, and
  `context_request_switch_from_isr(to)` that emits the exact Xtensa
  windowed-ABI save/restore sequence with a compiler-owned machine frame and
  writes the initial frame/CP/TLS areas. The compiler owns register
  selection/layout, so no user assembly or FFI is exposed. Context switches
  must preserve FPU and per-task TLS/THREADPTR/emulated-TLS state and work from
  the bootstrap/main context for first-task start.
- Interrupt handler support: `@interrupt("xtensa")` or a sealed callback type
  that emits proper save/restore/rfe and allows calling Blood code, plus
  `std.port.irq_alloc(source, priority)` / `irq_enable` / `irq_clear` wrappers
  for ESP32-S3 interrupt matrix/allocator registers (pure MMIO where
  possible).
- A static pinned-root primitive so captureless interrupt handlers can reach
  the single RTOS port state without mutable globals or FFI, e.g.
  `set_root<T>(move value)` and `with_root<T, R>(|mut T| -> R)` (type-checked,
  once-initialized, accessible from task and ISR context). Stored `fn` values
  cannot capture state, so without this an ISR handler cannot call into the
  kernel/port.
- Interrupt/tick/cross-core helpers: generic `irq_register(source, priority,
  handler: fn(u32) -> ())`, enable/disable/clear; per-core periodic
  `tick_timer_start(core, hz, handler: fn() -> ())`/`stop`; `cycle_count()` for
  tick catch-up; and `send_crosscore_yield(core)` plus cross-core handler
  registration. Interrupt entry must save full task context, use a per-core
  ISR stack, run handlers with kernel-aware interrupts masked at the syscall
  level, and perform any `context_request_switch_from_isr` on interrupt exit.
- `@section(".iram...")` or a target section attribute for ISR-safe code
  (interrupt entry/exit, context switch, critical sections, tick/cross-core
  handlers) and internal-RAM stack/root storage.
- Optional per-task TLS/threadptr access if Blood TLS lowering needs it on
  Xtensa (current emulated-TLS path may be enough for single-threaded; a
  per-task runtime model would use THREADPTR).

In the pure kernel, `Kernel.enter_critical`/`exit_critical` only track the
nesting count; they do not mask interrupts, because Blood currently exposes no
interrupt-mask primitive on this target. `std.sync` fences/atomics do not
replace that mask around multi-field kernel updates or spinlock ownership.

Until these exist, do not add C/assembly shims, do not claim an ESP32-S3
runtime, and keep the pure kernel + deterministic host port complete and
tested. Each primitive should land with its own Blood tests and port contract
tests, then `port/esp32s3.blood` can implement the port contract without any
FFI.
