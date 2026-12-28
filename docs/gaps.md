# Pure-Blood ESP32-S3 port status and gaps

The kernel core is pure Blood and target-independent. The ESP32-S3 port in
`port/esp32s3.blood` implements the port contract against the pure-Blood
target interface (`std.target`, `std.port`, `@section`), with no C, assembly,
FFI, or hand-written shims. Verified on ESP32-S3 (Xtensa LX7) hardware;
ESP32-C6 (RISC-V) support and testing is in progress.

## Landed by Blood target support

- `@section(".iram1.text")` function placement (noinline sectioned functions).
- `std.target` low-level primitives: `irq_save`/`irq_restore`, `core_id`,
  special-register read/write (`Ps`, `Cpenable`, `Ccount`, `Ccompare0/1/2`,
  `Interrupt`, `Intenable`, `Threadptr`, `Intclear`), compiler-owned
  `context_prepare`/`context_switch`, and `halt`.
- `std.port`: critical sections, `core_id`, `in_isr`, `fence`,
  `cycle_count`, `ContextId` lifecycle (`context_create`, `context_switch`,
  `context_destroy`, `context_current`,
  `context_request_switch_from_isr`), multi-slot heap-backed pinned roots
  (`RootId`, `set_root`, `find_root`, `with_root` — arbitrary `?Discard`
  values including captureless `fn` fields, up to 32 independent slots),
  IRQ registration/enable/disable/clear, `tick_timer_start`/`stop`,
  `send_crosscore_yield`, and `register_crosscore_handler`.
- `port/esp32s3.blood` type-checks with the target compiler and sealed std
  store, including the cross-core spinlock (`std.sync.Atomic<u32>` in the
  root), task start/delete/reap, tick/cross-core ISRs, and blocking wrappers
  for queues, event groups, stream/message buffers, notifications, and timers.

## Verification status

Verified on the ESP32-S3 (Xtensa LX7) board: startup and console output, root
init, task spawn, context switch and yield, tick-driven delay, queue timeout,
blocked notification wake, one-shot timer callback dispatch outside the
spinlock, self-IPI and cross-core IRQ delivery, and concurrent dual-core SMP
scheduling. Check, lint, host tests, ELF, and staticlib builds pass with the
target compiler.

## Remaining gaps

1. **Release/upstream:** no released compiler has `std.port`, `std.target`,
   `@section`, and the `esp32s3` target yet. They are published on the public
   fork [jasontally/blood](https://github.com/jasontally/blood), branch
   `pureblooded-target` (based on Blood v0.0.26). `package.blood` loads
   `port/` unconditionally, so device builds need a compiler built from that
   branch and its sealed std store until those primitives reach a release.
2. **ESP32-C6 (RISC-V):** support and testing is in progress. No ESP32-C6
   build or hardware result is claimed yet.
3. **Other targets and boards:** not tested; only the Waveshare
   ESP32-S3-Touch-LCD-1.85C board with ESP32-S3 (dual-core Xtensa LX7) is
   verified.
4. **Hardware-only FreeRTOS tests:** FPU/PIE/DSP/watchpoints, spinlock timing,
   and tickless idle tests are not ported or claimed.

## Design constraints kept

- Kernel core remains target-independent and deterministic; host tests cover
  scheduling, blocking attempts/continuations, queues, event groups, stream
  buffers, notifications, timers, and SMP scheduling rules.
- The port never holds a root borrow across a context switch; kernel state is
  guarded by local interrupt masking plus one cross-core spinlock.
- All port APIs are Blood-native; no C runtime, newlib, heap-caps, globals,
  FFI, or foreign shims are used.
