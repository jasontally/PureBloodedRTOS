# Architecture

## Goal and constraints

PureBloodedRTOS reproduces the FreeRTOS kernel shipped in ESP-IDF (V10.5.1,
ESP-IDF SMP modified) in pure Blood. There is no C, assembly, FFI, or generated
non-Blood source in this repository. Behavior follows the reference kernel
unless a Blood rule forces a difference; every such difference is listed in
[differences.md](differences.md).

The reference is ESP-IDF's [FreeRTOS-Kernel](https://github.com/espressif/esp-idf/tree/master/components/freertos/FreeRTOS-Kernel)
plus the ESP-IDF wrapper in [components/freertos](https://github.com/espressif/esp-idf/tree/master/components/freertos).

## Layers

1. **Kernel core (pure, platform independent)** - scheduler state, task
   records, intrusive event/state lists, tick processing, priority inheritance,
   task notifications, queues, semaphores, mutexes, queue sets, event groups,
   stream/message buffers, and software timers. It performs no hardware access
   and does not switch stacks.
2. **Port contract** - the small set of operations a platform must supply:
   critical-section enter/exit, interrupt nesting state, tick source and tick
   hook delivery, current-core id, cross-core yield, task context creation and
   destruction, and context switch/resume. The pure kernel calls no port code;
   the API runner and port drive the kernel.
3. **API runner** - reproduces blocking FreeRTOS API behavior by retrying an
   operation after the port resumes the task. The kernel exposes each blocking
   operation as an attempt that either completes or records the current task
   as blocked and returns `Blocked`. This is the same loop the reference C
   code uses around `vTaskPlaceOnEventList` / `portYIELD_WITHIN_API`, written
   without a context-switch primitive inside the kernel.
4. **Ports**
   - `sim`: deterministic host port used by `blood test`. It runs explicit
     task scripts/actions and switches logical tasks; no OS threads and no
     timing dependence.
   - `esp32s3`: Xtensa LX7 / ESP32-S3 port (`port/esp32s3.blood`). The port
     implementation is shared across targets in `port/common.blood` and uses
     `std.port`/`@section`; `port/esp32s3.blood` only supplies target facts
     (dual-core support, stack word size). Register/timer/MMIO, interrupt, and
     context-switch support live behind `std.port` in the compiler runtime,
     pure Blood with no C, assembly, or FFI shim. Verified on ESP32-S3
     hardware; the ESP32-C6 (RISC-V) target uses the same shared port with
     `port/esp32c6.blood` target facts and a SYSTIMER/PLIC interrupt tick,
     verified on C6 hardware; see [gaps.md](gaps.md) and [port.md](port.md).

## Kernel ownership model

FreeRTOS uses global mutable state and raw pointers. Pure Blood has neither
mutable globals nor raw self-referential pointers, so the kernel state is an
owned `Kernel` value and all kernel objects have stable integer handles stored
in tables owned by the kernel (tasks, list nodes, list headers, timers). A
handle is a u32; `0` is reserved as the absent/NULL value. Calling an operation
with an invalid or stale handle traps, matching a FreeRTOS assert/undefined
handle access but failing closed.

The intrusive doubly-linked lists are preserved as an index-based model:

- `ListNode { next, prev, owner, value, linked }` lives in the kernel node
  table. Each task owns two nodes (state item and event item); each timer owns
  its timer-list node.
- `List { head, tail, len }` is a header stored in the kernel list table.
  Components hold a `ListId` for their wait lists.
- Ordering rules match `list.c`: `insert` keeps ascending `value`, `insert_end`
  appends, removal is O(1), and `owner_of_next` advances in list order.

Task handles are task-table indices, not TCB addresses. Queue, semaphore,
mutex, event-group, stream-buffer, and timer objects can be separate Blood
values (typed, owned by the caller) because their wait lists refer to kernel
list IDs and task IDs, never to object addresses.

## Tasks and scheduler

- Fixed configuration is carried in `Config` with ESP-IDF defaults:
  25 priorities, 1000 Hz tick, up to 2 cores, 1 notification entry by default,
  17-byte task-name limit, time slicing, preemption, idle/timer task hooks
  controlled by the runner.
- Priorities are `0..configMAX_PRIORITIES-1`; priority 0 is idle. Static
  creation and dynamic creation are represented by one task record plus a
  `dynamic` flag. Stacks/contexts are opaque port resources (`ContextId`), with
  stack depth/start/high-water metadata kept by the kernel where the port can
  supply it.
- Scheduler states: running, suspended per core (`suspend_all` nesting count),
  not started, and ISR nesting (port supplied). Tick count is 32-bit wrapping
  per FreeRTOS (`TickType`), with delayed and overflow delayed lists; when the
  tick wraps the delayed/overflow list pointers swap, exactly as in `tasks.c`.
- Ready lists: one unsorted list per priority. Selection scans from the
  highest priority down (port-optimized selection is not used). With time
  slicing enabled, `task_select_next` rotates the current task to the end of
  its priority list when another task of equal priority is ready. Idle task
  yields as configured.
- Event lists hold tasks sorted by `configMAX_PRIORITIES - priority` ascending
  (highest priority first), with the top bit marking an event-list value "in
  use" by a subsystem (event groups, stream buffers, notifications). Timeouts
  move the task between the event list and the delayed list; wakeup removes it
  from both.
- Scheduler suspension keeps unblocked tasks on the per-core pending-ready
  list until `resume_all`, which also drains pended ticks. Deletion of a task
  waiting to terminate leaves it for the idle task cleanup step, matching
  `prvCheckTasksWaitingTermination` and the `uxDeletedTasksWaitingCleanUp`
  count.
- Multiprocessor support follows ESP-IDF's dual-core model: per-core current
  task, pending ready list, scheduler-suspended count, idle task, yield flag;
  task affinity 0, 1, or `NO_AFFINITY`; core 0 increments the tick and other
  cores only observe it; selection picks the highest-priority compatible task
  not running on the other core. Single-core mode has identical API behavior
  with core ids forced to 0.

## Blocking operations

A blocking operation has three pure pieces:

1. **Fast path** - perform the operation under a critical section; complete if
   possible.
2. **Block step** - check timeout (after consuming time already waited), place
   the current task on the object's event list and the delayed list (or
   suspend list for infinite wait), retire `ticks_to_wait` bookkeeping, and
   return `Blocked`.
3. **Retry** - after resume, re-check timeout and room/data, then complete or
   block again.

The runner wraps these with the port's switch request. This preserves FreeRTOS
return values: `pdPASS`/`pdFAIL`, queue send/peek/receive success, semaphore
take, event bits, bytes sent/received, notification values, timer command
results. ISR variants never block and report `higher_priority_task_woken`.

## Synchronization hardware abstraction

The kernel exposes critical-section scopes that bracket state mutation. On a
single core this is interrupt masking (or a no-op in the deterministic port);
on SMP it also acquires the kernel/object spinlock in the order defined by the
reference lock hierarchy (kernel -> queue, event group, stream buffer, timer,
queue registry). The core preserves the observable critical-section nesting
and the rule that scheduler-suspension may replace critical sections in
`..._FROM_ISR`/timer paths as in the reference. The actual spinlock/atomic and
interrupt-mask primitives are port operations; `std.sync.Atomic` and fences
are available in pure Blood for the SMP implementation.

## Queue, semaphore, mutex, event group, stream buffer, timer

- **Queue<T>** is a typed ring buffer matching copy-in/copy-out queue
  semantics. Length is the maximum queued items; a zero-size semaphore is a
  count in `[0, max]` (binary is `[0,1]`). Send positions: back, front,
  overwrite (length 1). ISR send/receive variants update lock counts and
  return whether a higher-priority task was woken. Mutexes carry holder task
  and recursive count, implement priority inheritance/disinheritance, and
  disinherit after timeout. Queue sets notify a set's queue when a member is
  sent.
- **EventGroup** tracks 32 bits with the top control-bit range reserved for
  wait-item encoding: clear-on-exit, unblocked-by-set, wait-for-all. Set bits
  wakes every waiter whose condition now matches in event-list order; sync
  participates in the rendezvous exactly like `xEventGroupSync`.
- **StreamBuffer** is a byte ring of capacity `length` with one byte kept for
  full/empty disambiguation (`spaces = length - 1`), trigger level, one
  waiter to send and one to receive, and direct task notification on
  send/receive completion. Message buffers add a length prefix and preserve
  message boundaries, rejecting too-small receive buffers without consuming
  the message.
- **Timer** objects live in the timer service: per-core active/overflow list
  pair sorted by expiry, a command queue to the timer task, auto-reload with
  backlog catch-up callbacks, one-shot expiry, change-period/start/stop/reset/
  command-from-ISR/pend-function-call, and timer ids. Callbacks are Blood
  function values (`fn(TimerId) -> ()`) or a test-friendly command; see
  differences.

## Tick and timer service

`tick_increment` implements `xTaskIncrementTick`: pending ticks while suspended,
delayed list unblocking at `xNextTaskUnblockTime`, overflow swap, and time
slicing/preemption yield request. `tick_increment_other_cores` implements the
ESP-IDF SMP observation path. The timer service task is modeled in the kernel
and driven by the runner/port (command processing, next expiry, block until
expiry or command), so it is testable without a hardware timer.

## ESP32-S3 port target

The reference port uses Xtensa windowed ABI registers, separate interrupt
stacks per core, CPSA (FPU/coprocessor) save areas, TLS/THREADPTR areas,
interrupt stack frames, `_frxt_int_enter/_frxt_int_exit`, `vPortYield`,
`_frxt_dispatch`, `vPortYieldFromInt`, CCOUNT/SYSTIMER tick setup, cross-core
interrupt yield, and spinlock/critical-section nesting. The pure-Blood port
uses Blood compiler/std primitives for interrupt save/restore, special
registers, context create/switch, vectors, and ISA/tick/cross-core dispatch;
no C, assembly, or FFI shim is used. It is verified on ESP32-S3 (Xtensa LX7)
hardware; the ESP32-C6 (RISC-V) direct-switch port uses a SYSTIMER
target0/PLIC interrupt tick with preemptive switch at ISR exit and is verified
on C6 hardware. See
[port.md](port.md) for the design and verification summary and
[gaps.md](gaps.md) for remaining gaps.

## Testing

Tests are pure Blood tests by subsystem, named after reference behavior and
mapped to the ESP-IDF/upstream test corpus in [test-plan.md](test-plan.md).
Kernel tests drive the pure state machine directly (task create, tick,
suspend/resume, queue attempts, ISR variants) with deterministic lists and
handles. The finish gate is `blood check`, `blood lint`, `blood test`. Every
permanent code change goes through the review gate and has a recorded review
in `docs/reviews/`.
