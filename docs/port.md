# ESP32-S3 port (`port/esp32s3.blood`)

Status: implemented against the target interface contract in
`/Users/jtally/blood/blood-target/docs/pureblooded-target.md` (`std.target`,
`std.port`, `@section(".iram1.text")`). With the fresh target-branch compiler
(`/tmp/blood-dev`, 00:16) and sealed std store (`/tmp/stdstore-pureblooded`,
00:17), `blood check` and `blood lint` pass with `port/` loaded. Target
`esp32s3` ELF/staticlib emission is blocked on target compiler bugs (section
attribute LLVM ordering and an undefined LLVM value in the probe build); see
"Pending" below.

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
  kernel task plus a wrapped target context (`user_task_entry`). The wrapper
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

- `tick_isr` (IRAM section): takes the lock, sets the active core, calls
  `Kernel.tick_increment` (kernel internally treats core 1 as tick observer),
  kicks the other core if needed, selects the next task when a switch is
  required, releases the lock, and requests the switch through
  `std.port.context_request_switch_from_isr`.
- `crosscore_isr` (IRAM section): takes the lock, checks
  `yield_pending_core(core)`, selects and requests a switch if pending,
  releases the lock.

## Build and verification

Host release compiler (`~/.blood/bin/blood`, 0.0.23) does not have
`std.port`/`@section`, so `package.blood` keeps `unloaded: ["port/"]`; remove
that entry when building with a compiler that provides the target contract.

Target-branch check/lint (from a copy with `port/` loaded):

```sh
BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev check .
BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev lint .
```

Both pass: `ok: check`, `ok: 0 lint findings`.

Target build (`--target esp32s3` ELF or `--emit staticlib`) currently fails in
target compiler emission:
- `@section` functions emit `noinline section ".iram1.text" align 64 #0 {`,
  rejected by esp-clang/LLVM (`expected '{' in function body`).
- With `@section` lines temporarily stripped in a probe copy, emission reaches
  LLVM then fails with `use of undefined value '%r_2'` in `ret i8 %r_2`.
Both are reported to the target owner; port check/lint is clean.

## Pending / coordination

- Target piece: fix `@section` LLVM attribute ordering and the undefined
  `%r_2` LLVM value in the target probe build, finish context/IRQ/tick/
  cross-core runtime dispatch, and verify a target build of the port probe
  (standalone ELF/staticlib). Target check/lint of the port now passes.
- Compiler/std merge: once `std.port`/`std.target` are in the released
  compiler/std store, remove `unloaded: ["port/"]` from `package.blood` and
  run the target build/finish gate.
- Shared app state: multi-slot roots let app/platform pieces pin their own
  state roots; `RtosState` is found by type with `find_root<RtosState>()`.
- SMP: dual-core logic is implemented (per-core bootstrap/`start_secondary`,
  spinlock, cross-core kick, tick observer on core 1) but needs target
  runtime/hardware verification when target tick/cross-core dispatch lands.
- Hardware testing requires a coordinator hardware lease and backup per
  `resources/hardware.md`; no board access has been requested yet.
