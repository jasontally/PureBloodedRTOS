# ESP32-S3 port (`port/esp32s3.blood`)

Status: implementation started against the target interface contract in
`/Users/jtally/blood/blood-target/docs/pureblooded-target.md` (`std.target`,
`std.port`, `@section(".iram1.text")`).

The port is pure Blood and uses no C, assembly, FFI, or hand-written shims.
Target contract summary used by the port:

- `std.target`: `irq_save`/`irq_restore`, `core_id`, special registers,
  compiler-owned context prepare/switch, `halt`.
- `std.port`: `interrupt_save`/`restore`, `core_id`, `in_isr`, `fence`,
  `cycle_count`, `ContextId` lifecycle (`context_create`, `context_switch`,
  `context_destroy`, `context_current`,
  `context_request_switch_from_isr`), pinned root (`set_root`/`with_root`),
  IRQ registration, `tick_timer_start`/`stop`, `send_crosscore_yield`,
  `register_crosscore_handler`.
- `@section(".iram1.text")` for ISR entry handlers and context-sensitive
  paths.

Implemented in `port/esp32s3.blood`:

- `RtosState` pinned root holding `Kernel`, `TimerService`, per-task
  `ContextId` table, scheduler/tick state.
- `init(Config)`, `with_rtos`, `start(hz)`, `spawn(...)`,
  `delete_task(...)`, `yield_now()`, `delay(ticks)`,
  `delay_until(previous, increment)`, `current_task()`,
  `suspend_task`, `resume_task`, `resume_from_isr`,
  `send_crosscore_yield`, `halt`.
- Internal idle and timer-daemon task entries that call the pure kernel
  (`idle_step`, `TimerService.process`/`daemon_wait_attempt`), destroy reaped
  contexts, and yield through the port switch.
- Tick ISR handler (`tick_isr`) driving `Kernel.tick_increment` and
  ISR-deferred context switch; cross-core handler for pending yields.
- Deferred self-delete cleanup through the idle task context reaper;
  external deletes destroy the target context immediately.
- `delete_task`/`spawn`/delays/blocking wrappers mask interrupts around
  kernel state updates and context switches.

Pending / coordination:

- `std.port` implementations for context table/create/destroy/root/IRQ/tick/
  crosscore are landing on `pureblooded-target`; the port source is excluded
  from the host (0.0.23 release) `package.blood` load via
  `unloaded: ["port/"]` so host kernel tests stay green until the target
  compiler with `std.port` is available. Once the target compiler is
  published/available, load `port/esp32s3.blood` with it and build the
  target staticlib/ELF probe.
- Queue/semaphore/event-group/stream-buffer blocking wrappers using the
  kernel attempt/continuation APIs on top of `switch_locked` are the next
  step, plus app-state sharing design (single pinned root vs user state) and
  dual-core startup/SMP testing.
- Added blocking wrappers around kernel attempt/continuation APIs for queues,
  semaphores/mutexes, event groups, stream/message buffers, notifications, and
  timer commands; wrappers mask interrupts over state updates and call
  `switch_locked`/`switch_from_isr_locked` with continuations.
- Target root limitation raised with target session: `std.port.set_root<T:
  std.Storable>` rejects the RTOS root because `Kernel`/`TimerService` hold
  captureless `fn` callback fields (structurally not Storable), and the
  current 480-byte root may be too small for `RtosState`. Requested either a
  `T: ?Discard` root bound with ~1 KiB capacity or a heap-backed root handle;
  port is written against `std.port` signatures and type-checked against a
  local mock.
- Hardware testing requires a coordinator hardware lease and backup per
  `resources/hardware.md`; no board access has been requested yet.
