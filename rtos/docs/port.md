# RTOS port: shared layer + target descriptions (`port/common.blood`, `port/esp32s3.blood`)

Status: the port implementation is shared across targets in
`port/common.blood`, written against the pure-Blood target interface
(`std.target`, `std.port`, `@section(".iram1.text")`). `port/esp32s3.blood`
is the ESP32-S3 target description (`PORT_DUAL_CORE = true`); the
`StackType_t` width is a runtime target fact in `port/common.blood`
(`port_stack_word_bytes`: 4 on Xtensa/RV32, 8 on RV64 `PortMode == 2`). The
QEMU `virt` RV64 port (1-2 harts, per-hart CLINT machine timer, CLINT MSIP
cross-core yield, per-hart PLIC contexts) uses the same shared port and
`port_dual_core()` returns true for `PortMode == 2`; secondary harts enter
through `std.port.start_core1` and `start_secondary()`. For the RV32 QEMU
`virt` port, call `std.port.select_machine(.QemuVirt)` before `init`; it
selects `PortMode == 3` with CLINT tick and PLIC claim/complete while
ESP32-C6 remains the RV32 default (`PortMode == 1`). QEMU `sifive_e` uses the
same `PortMode == 3` RV32 runtime path with `select_machine(.SifiveE)` (32.768 kHz
CLINT timebase, PLIC source 3 UART0, XIP flash `0x20400000` with 16 KiB DTIM
`0x80000000`); see `apps/QemuSifiveEProbe/`. QEMU `microchip-icicle-kit` selects
`.MicrochipIcicle` on the RV64 path (1 MHz CLINT, MMUART0 `0x20000000` 16550 stride 4 on
PLIC source 90; `std.port` allocates 192 RV64 IRQ slots per hart); see
`apps/QemuMicrochipIcicleProbe/`. QEMU `spike` selects `.Spike` on the RV64 path
(10 MHz CLINT, HTIF console/exit, no PLIC); see `apps/QemuSpikeProbe/`. QEMU `opentitan`
selects `.Opentitan` on the RV32 path (ibex-uart `0x40000000`, PLIC `0x48000000`, ibex-timer
`0x40100000` at 10 kHz; the single-core lock uses a plain load/store because Ibex has no A
extension); see `apps/QemuOpentitanProbe/`. QEMU `k230` selects `.K230` on the RV64 path
(ACLINT `0xF04000000` at 10 MHz, PLIC `0xF00000000` source 16, ns16550 UART0 `0x91400000`
stride 4, ELF via `-bios` at `0x08000000`); see `apps/QemuK230Probe/`. QEMU `milkv-duo` selects
`.MilkvDuo` on the RV64 path (ACLINT `0x74000000` at 10 MHz, PLIC `0x70000000` source 44,
DesignWare UART0 `0x04140000` stride 4, 64 MiB RAM at `0x80000000`); see
`apps/QemuMilkvDuoProbe/`. QEMU `riscv-server-ref` selects `.RiscvServerRef` on the RV64
path (ACLINT mtimer `0x02000000`, no PLIC, NS16550 `0x10000000`, 10 MHz); see
`apps/QemuRiscvServerRefProbe/`. QEMU `tt-atlantis` and `xiangshan-kunminghu` select
`.TtAtlantis` and `.XiangshanKunminghu` on the RV64 path (ACLINT at `0xa2180000` 1 GHz /
`0x38000000` 1 MHz, stride-4 UART at `0xd4110000` / `0x310b0000`, no PLIC); see
`apps/QemuTtAtlantisProbe/` and `apps/QemuXiangshanKunminghuProbe/`. QEMU
`shakti_c` selects `.ShaktiC` on the RV64 default ACLINT/PLIC path (ACLINT
`0x02000000` at 10 MHz, PLIC `0x0c000000`, Shakti UART `0x00011300`, boot ELF
at `0x80000000` via `-bios`; PLIC has no wired source so the IRQ check is
skipped); see `apps/QemuShaktiCProbe/`. QEMU UART
console/RX, machine time (`std.port.qemu_time_now`/`qemu_time_hz`), seeded
random, and wired NICs live in `chips/qemu`; DeviceVerify and Blood demo
entries for QEMU `virt` (RV64/RV32) and `sifive_u` (RV64) are under
`apps/Qemu*DeviceVerify*`, `apps/Qemu*BloodDemo*`, and `apps/QemuDeviceVerifyKit/`.
A new target adds its
own description file and kernel/port fixes, not a copy of the port. `blood check` and `blood lint` pass
with `port/` loaded, and `blood build --target esp32s3` builds both ELF and
`--emit staticlib` port probes. Verified on ESP32-S3 (Xtensa LX7) hardware,
including dual-core SMP; the ESP32-C6 (RISC-V) single-core direct-switch port
uses a SYSTIMER target0 periodic interrupt routed to PLIC CPU line 2, with
preemptive context switch at ISR exit, and is verified on C6 hardware.

The port is pure Blood and uses no C, assembly, FFI, or hand-written shims.

## Target contract used

- `std.target`: `irq_save`/`irq_restore`, `core_id`, special registers,
  compiler-owned context prepare/switch, `halt`.
- `std.port`: `interrupt_save`/`restore`, `core_id`, `in_isr`, `fence`,
  `cycle_count`, `ContextId` lifecycle (`context_create`, `context_switch`,
  `context_destroy`, `context_current`,
  `context_request_switch_from_isr`), multi-slot pinned roots
  (`RootId`, `set_root`, `find_root`, `with_root`), IRQ registration,
  `tick_timer_start`/`stop`, `send_crosscore_yield`,
  `register_crosscore_handler`.
- `@section(".iram1.text")` for ISR entry handlers and context-sensitive
  paths.

## Design

### Root state and cross-core lock

- `init(Config)` builds `Kernel` + `TimerService`, pins one `RtosState` root
  with `std.port.set_root` (heap-backed multi-slot root, so no Storable bound
  or size ceiling), and returns. `RtosState` holds the kernel, timers,
  per-task `ContextId` table, per-task user entry table, startup flags, and a
  `std.sync.Atomic<u32>` spinlock.
- `with_rtos_setup` is the setup-only public root accessor: it masks local
  interrupts, takes the kernel spinlock, borrows the root found with
  `std.port.find_root<RtosState>()`, unlocks, and restores interrupts. It is
  non-reentrant: `f` must not call a port API or user callback and must not
  context switch. Setup/app code uses it to create kernel objects (queues,
  event groups, etc.) with the matching `*_attempt`/blocking port APIs.
- Cross-task/ISR mutations mask local interrupts with
  `std.port.interrupt_save`, take the spinlock, mutate the kernel through a
  short root borrow, and release the lock before any `context_switch` or ISR
  return. No root borrow is held across a switch.
- User callbacks never run under the spinlock: timer callbacks/pended calls,
  idle hook, tick hook, and TLS delete callbacks are resolved under the lock
  and invoked after unlock (the kernel keeps inline invocation as its default
  for deterministic kernel tests; `init` enables the deferred port mode).
- Deleted tasks that were running (`delete_task` self or other core) are
  marked zombies carrying their exact `ContextId`; their target contexts are
  destroyed by `after_switch` on the owning core after the context switch has
  actually left the old stack. Idle reaping destroys non-zombie contexts and
  skips zombie ones. A zombie's stack is retained until its core next switches
  (external delete kicks that core; self-delete switches immediately). A task
  deleted before first run leaves via `abandon_deleted_task`.
- Cross-core wakeups: after kernel operations, the port checks
  `Kernel.yield_pending_core(other)` and calls
  `std.port.send_crosscore_yield(other)` when needed.

### Stack budget (ESP32-S3)

Each task stack consumes `stack_depth` words × 4 bytes (`stack_bytes`), plus
context/TCB metadata, from the target's static Blood heap (the same heap used
by `RtosState` Vectors and application `Vec`/`String` allocations). The
ESP32-S3 target runtime reserves a **32 KiB** heap, 8 KiB total ISR stacks
(4 KiB/core), an 8 KiB core-1 stack, and 4 KiB emulated TLS. Budget every task
set as `sum(depth_words) * 4 + metadata <= 32 KiB`; the dual-core probe uses
two 2048-word tasks plus two 384-word idle tasks = 19,456 stack bytes, leaving
about 12 KiB for metadata/objects. The 384-word idle stack is 1536 bytes,
matching ESP-IDF `CONFIG_FREERTOS_IDLE_TASK_STACKSIZE=1536`. Larger task sets
need a larger heap or smaller stacks. The default linker uses the full
IRAM/DRAM layout and a 32 KiB main stack with `__stack_top = 0x3FCF0000`;
the port does not hardcode the stack top. The word-to-byte conversion is
exercised by the target probes; `port/` needs the target compiler and cannot
be checked by the host release compiler, so no host unit test covers it.

### Stack and data address aliases (ESP32-S3)

ESP32-S3 IRAM at `0x40370000..0x40378000` has no data alias; D/IRAM maps to
the data alias `0x3FC88000..0x3FCF0000`. Stack pointers and data/bss accesses
in the `0x403...` alias trap (`EXCCAUSE=3`). The port does not hardcode stack
addresses: `std.port.context_create` allocates each task stack in valid data
SRAM and returns a data-alias stack pointer. The linker script and
`BootTarget`/bootstrap stack top must use the data alias; the ESP32-S3 linker
splits IRAM text at `0x40370000+` and DRAM rodata/data/bss/stack at
`0x3FC88000+`. Port probes now place `.iram1.vectors`/`.text` in IRAM and
`.rodata`/`.data`/`.bss` in DRAM.

### Tasks and startup

- `start(hz)`: creates the timer daemon (if enabled) and idle-task contexts,
  starts the scheduler, registers the cross-core handler and current core's
  tick timer, selects the first task, releases the lock, and switches from
  the bootstrap context. It does not return to the caller.
- `start_secondary()`: called on core 1 after `start` on core 0; registers
  core 1's cross-core/tick handlers, selects core 1's task, and switches from
  core 1's bootstrap context. Returns `false` until the primary `start` has
  completed; the boot/secondary entry can retry.
- `spawn(name, stack_depth, priority, param, core_id, entry)`: creates the
  kernel task plus a wrapped target context (`user_task_entry`). Stack depths
  are FreeRTOS `StackType_t` words; the port converts them to bytes (`*4`,
  minimum 1024 bytes, cap `0xFFFF_FFF0`; `spawn` returns 0 for a depth above
  `0x3FFF_FFFC` words). `std.port.context_create` rounds the size up to
  16-byte alignment. The wrapper
  looks up the task's entry function, runs it with `param`, then self-deletes
  through `delete_task(0)` and halts if it somehow returns.
- `delete_task(task)`: deletes through the kernel; if the kernel actually
  deallocated the task (not self/other-core running), the target context is
  destroyed immediately. Self/other-core deletions enter the termination list
  and are reaped (context destroyed) by the idle task.
- Idle and timer-daemon task entries call `Kernel.idle_step` and
  `TimerService.process`/`daemon_wait_attempt`, switch only after releasing
  the lock, and reap terminated contexts.
- `yield_now`, `delay`, `delay_until`, `current_task`, `suspend_task`,
  `resume_task`, `resume_from_isr`, `send_crosscore_yield`, `halt`.
- `select_initial_locked` forces the first switch from a bootstrap context even
  when the kernel's current task id already names the selected task.

### Blocking wrappers

The port exposes FreeRTOS-style wrappers over the pure kernel's
`*_attempt`/continuation APIs:

- Queues: `queue_send`, `queue_receive`, `queue_peek`, `queue_take`,
  `queue_take_recursive`, `queue_give`, `queue_give_recursive`, and
  `*_from_isr` variants.
- Event groups: `event_set_bits`, `event_clear_bits`, `event_wait_bits`,
  `event_sync`, `event_set_bits_from_isr`.
- Stream/message buffers: `stream_send`, `stream_receive`,
  `stream_send_from_isr`, `stream_receive_from_isr`.
- Notifications: `notify_task`, `notify_task_from_isr`, `notify_wait`,
  `notify_take`.
- Timers: `timer_create`, `timer_start`, `timer_reset`, `timer_stop`,
  `timer_change_period`, `timer_delete`, `timer_is_active`, timer-id/reload/
  period/expiry accessors.

Blocking wrappers retry the kernel attempt after each resume with the
returned `WaitContinuation`, preserving timeout state; one-shot waits use the
kernel `*_finish` calls after resuming. Timer callbacks and pended calls run in
the daemon task after the lock is released; as in FreeRTOS, a callback must not
issue a blocking timer command that waits on the daemon itself.

### Interrupt handlers

- `*_from_isr` wrappers mask local interrupts before taking the kernel lock
  and restore them before returning. They are still intended for ISR context;
  masking prevents a same-core tick ISR from deadlocking if a task calls one
  incorrectly.
- `tick_isr` (IRAM section): takes the lock, sets the active core, calls
  `Kernel.tick_increment` (kernel internally treats core 1 as tick observer),
  kicks the other core if needed, selects the next task when a switch is
  required, releases the lock, and requests the switch through
  `std.port.context_request_switch_from_isr`.
- IRQ numbering (platform/runtime `a6a2410`): tick core 0 = CPU IRQ 6, tick
  core 1 = CPU IRQ 15, cross-core software interrupt = CPU IRQ 0. The port
  passes handlers through `std.port.tick_timer_start` /
  `register_crosscore_handler` and does not hardcode old 8/9 numbers; those
  IRQs are reserved and `runtime.irq_route` rejects them.
- `crosscore_isr` (IRAM section): takes the lock, checks
  `yield_pending_core(core)`, selects and requests a switch if pending,
  releases the lock.

## Build and verification

Building or integrating the port needs a Blood compiler with the target and the
`std.hw`, `std.target`, `std.port`, and `@section` primitives; no released
compiler has them yet. They are published on the public fork
[jasontally/blood](https://github.com/jasontally/blood): branch
`pureblooded-target` for `esp32s3` (based on Blood v0.0.29), branch `riscv-port`
for ESP32-C6, and branch `riscv64-port-v0.0.29` for QEMU RISC-V. Build the
matching branch and seal its std store with `blood build --std-store DIR`, then
run with that compiler and `BLOOD_STD_STORE=DIR`. `package.blood` loads `port/`
unconditionally; do not use the release compiler for this package.

```sh
blood check .
blood lint .
blood test .
blood build --target esp32s3 purebloodedrtos.main -o portprobe.elf
blood build --target esp32s3 --emit staticlib purebloodedrtos.main -o libportprobe.a
```

Host kernel tests pass. The port probe builds a 32-bit Xtensa ELF executable
and a C-callable static archive, exercising `init(Config)`, `spawn(...)`, and
`current_task()` with root setup, task context creation, and `@section`
ISR/task entries. Target support required along the way: `std.port.with_root`
root-slice lowering, `@section` LLVM attribute ordering, unit/noreturn result
lowering (`std.target.halt`), and pure-Blood 64-bit divide/mod helpers.

## Verification status

- **Host:** deterministic tests cover scheduling, blocking attempts and
  continuations, queues, event groups, stream/message buffers, notifications,
  timers, and SMP scheduling rules.
- **ESP32-S3 (Xtensa LX7) hardware:** verified startup, console output, root
  init, task spawn, context switch and yield, tick-driven delay, queue timeout,
  blocked notification wake, timer callback dispatch outside the spinlock,
  self-IPI and cross-core IRQ delivery, and concurrent dual-core SMP
  scheduling. IRQ map: tick core 0 = CPU IRQ 6, tick core 1 = CPU IRQ 15,
  cross-core yield = CPU IRQ 0. Bootloader and application images were
  restored and booted after each probe.
- **ESP32-C6 (single-core RISC-V RV32IMAC) hardware:** verified with the
  direct-switch port and SYSTIMER target0 -> PLIC CPU line 2 interrupt tick at
  1000 Hz, `number_of_cores=1`, timers enabled. The 20-check probe passed with
  no panic: startup/yield/context switch, preemptive time slicing, delayed
  higher-priority wake, queues, notifications, event groups, stream/message
  buffers, software timers, tick delivery under a critical section, and a
  180 s smoke run (181,984 ticks). Timer-callback wake ran from the timer
  daemon task; no separate hardware peripheral ISR wake path was routed. See
  [c6-rtos-probe.md](../../chips/esp32c6/docs/reviews/c6-rtos-probe.md).
- **Remaining:** merge `std.port`, `std.target`, `@section`, `esp32s3` and the
  RISC-V targets into a Blood release; port the remaining hardware-only
  FreeRTOS tests. Hardware testing needs a backup of the board's flash image
  and the ability to recover through ROM download mode.
