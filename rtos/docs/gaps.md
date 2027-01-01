# Pure-Blood port status and gaps

The kernel core is pure Blood and target-independent. The port implementation
is shared in `port/common.blood`; `port/esp32s3.blood` and
`port/esp32c6.blood` supply target facts. The QEMU RISC-V machines reuse the
shared port with `std.port.select_machine`. All ports use the pure-Blood target
interface (`std.target`, `std.port`, `@section`), with no C, assembly, FFI, or
hand-written shims. Verified on ESP32-S3 (Xtensa LX7) and ESP32-C6 (RISC-V
RV32IMAC) hardware, and on the QEMU RISC-V machines in
`../../docs/qemu-riscv-platforms.md`.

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
- `port/esp32s3.blood` and `port/esp32c6.blood` type-check with the target
  compiler and sealed std store, including the cross-core spinlock
  (`std.sync.Atomic<u32>` in the root), task start/delete/reap, tick/cross-core
  ISRs, and blocking wrappers for queues, event groups, stream/message buffers,
  notifications, and timers.
- ESP32-C6 uses SYSTIMER target0 interrupts routed through PLIC CPU line 2 by
  `std.port.tick_timer_start`, with a preemptive switch at ISR exit. No
  cooperative polling is used.

## Verification status

Verified on the ESP32-S3 (Xtensa LX7) board: startup and console output, root
init, task spawn, context switch and yield, tick-driven delay, queue timeout,
blocked notification wake, one-shot timer callback dispatch outside the
spinlock, self-IPI and cross-core IRQ delivery, and concurrent dual-core SMP
scheduling. Check, lint, host tests, ELF, and staticlib builds pass with the
target compiler.

Verified on the ESP32-C6 (RISC-V RV32IMAC) board with the interrupt-driven
SYSTIMER/PLIC tick, `number_of_cores=1`, timers enabled, 1000 Hz tick, and six
software-timer slots: 20 of 20 probe checks passed, with no panic, backtrace,
watchdog, or reset. The probe covered startup/yield/context switch, preemptive
time slicing, a delayed higher-priority wake, queues (foreground blocking
receive, cross-task send wake, tick timeout, non-blocking full/empty), task
notifications (task wake, timeout, wake from a timer callback), event groups
(mask completion and timeout), stream and message buffers (trigger level, timeout,
blocking receive), software timers (one-shot callback outside the lock,
periodic/stop, reset, blocking command queue), tick delivery under a critical
section, and a 180 s smoke run at 1000 Hz (90,000/90,000/180 loop counts,
181,984 ticks, no panic). Host gates with the same compiler: 91/91 tests,
check ok, lint 0. Evidence:
[`PureBloodedESP32C6/docs/reviews/c6-rtos-probe.md`](../../chips/esp32c6/docs/reviews/c6-rtos-probe.md).

## Remaining gaps

1. **Release/upstream:** no released compiler has `std.port`, `std.target`,
   `@section`, or the ESP32/QEMU RISC-V targets yet. They are published on the
   public fork [jasontally/blood](https://github.com/jasontally/blood): branch
   `pureblooded-target` for `esp32s3`, branch `riscv-port` for
   `riscv32imac`/`riscv32imafc`, and branch `riscv64-port-v0.0.29` for
   `riscv64imac`/`riscv64imafdc`/`riscv64imafdcv`. `package.blood` loads
   `port/` unconditionally, so device builds need a compiler built from the
   matching branch and its sealed std store until those primitives reach a
   release.
2. **ESP32-C6 coverage limits:** the probe ran single-core with timers enabled
   and exercised wake from a software-timer callback (timer daemon task). It
   did not route a separate hardware peripheral ISR wake path. Only the
   Waveshare ESP32-C6-Touch-AMOLED-1.8 (V2) board is verified.
3. **QEMU RISC-V coverage:** the verified machines are listed in
   `../../docs/qemu-riscv-platforms.md`. `shakti_c` is deprecated in QEMU, has no
   wired PLIC source or NIC, and is UART-only (IRQ check skipped).
4. **Hardware-only FreeRTOS tests:** FPU/PIE/DSP/watchpoints, spinlock timing,
   and tickless idle tests are not ported.

## Design constraints kept

- Kernel core remains target-independent and deterministic; host tests cover
  scheduling, blocking attempts/continuations, queues, event groups, stream
  buffers, notifications, timers, and SMP scheduling rules.
- The port never holds a root borrow across a context switch; kernel state is
  guarded by local interrupt masking plus one cross-core spinlock.
- All port APIs are Blood-native; no C runtime, newlib, heap-caps, globals,
  FFI, or foreign shims are used.
