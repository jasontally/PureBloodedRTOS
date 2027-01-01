# Behavioral test plan and upstream mapping

Blood tests drive the pure kernel state machine deterministically. Each test
group names the reference behavior and the ESP-IDF/upstream tests it covers.

## tasks / scheduler

- create: static/dynamic, priority clamp, name truncation, idle creation at
  start, timer task creation, first-task scheduler-start rules; maps to task
  utilities and creation tests.
- scheduling: highest-priority ready selection, preemption on create/priority
  raise/queue unblock, yield same-priority rotation, time slicing, idle yield
  config, SMP affinity and per-core current selection; maps to
  test_priority_scheduling[_smp], test_yielding,
  test_freertos_scheduling_round_robin, test_preemption, upstream scheduler
  tests.
- delay: relative delay wake tick, delay-until absolute period, wrap around
  tick, infinite delay, scheduler-suspended pending ticks, abort delay; maps
  to test_task_delay, test_freertos_task_utilities, upstream delay tests.
- suspend/resume: self and external, resume-from-ISR woken flag, already
  suspended/ready cases, deletion of suspended task; maps to
  test_task_suspend_resume, upstream suspend tests.
- suspend-all/resume-all: nesting, scheduler state query, pending ready list,
  pending tick catch-up, yield-on-resume; maps to
  test_vTaskSuspendAll_xTaskResumeAll, upstream suspend-all tests.
- delete: self delete and termination cleanup, external delete of ready,
  delayed, event-blocked, suspended tasks, priority-aware yield, count; maps
  to test_freertos_task_delete, test_eTaskGetState.
- priorities: get/set, move ready list, raise/lower current, inheritance/
  disinheritance with mutexes, timeout disinherit; maps to
  test_task_priorities, test_freertos_mutex, upstream priority inheritance
  tests.
- notifications: array indexes, all actions, overwrite vs no-overwrite,
  increment, wait clear-on-entry/exit, take count clear/no-clear, timeout,
  state/value clear, ISR from-ISR woken flag; maps to
  test_freertos_task_notify and upstream notification tests.
- info/hooks/utilities: current handle, number of tasks, name lookup, state,
  tick count, scheduler state, IDLE/tick/task-tag hooks, stack high-water
  metadata, task number, TLS slots, system snapshot; maps to
  test_freertos_task_utilities, test_freertos_hooks, test_app_task_tag,
  trace utilities, upstream utility tests.
- critical sections: nesting count, ISR context rules, SMP lock ordering,
  missed yield; maps to port spinlock/critical tests.

## queue / semaphore / mutex / queue set

- queue basic: send/receive/peek/front/overwrite, full/empty return values,
  message count/spaces, reset, delete; maps to upstream queue tests and
  test_freertos_backported_functions/debug functions.
- queue blocking: wait for space/data, timeout, multiple waiters priority
  order, wake on send/receive, timeout removal from event list; maps to
  upstream queue tests.
- ISR queue: send/receive/give from ISR, woken flag, lock counts / unlocked
  wakeup, empty/full queries; maps to upstream queue ISR tests.
- semaphore: binary/counting limits, give/take, blocking, ISR give, delete;
  maps to upstream semaphore tests.
- mutex: lock/unlock, holder query, recursive counts, priority inheritance
  and disinheritance, timeout disinherit, give from non-holder failure,
  contention order; maps to test_freertos_mutex, upstream mutex tests.
- queue sets: create/add/remove/member validation, send notification to set,
  select with timeout, select from ISR; maps to test_queuesets.

## event groups

- set/clear/get bits, wait any/all, clear-on-exit on success and timeout,
  block ordering by priority, multiple waiters, set from task/ISR, sync
  rendezvous and bits return, delete; maps to test_freertos_eventgroups and
  upstream event group tests.

## stream / message buffers

- stream: send/receive partial, trigger level, spaces/bytes available,
  zero-byte/large send, blocking send/receive and timeouts, reset, delete,
  single-byte interleaved task pattern, ISR send/receive; maps to
  test_stream_buffers and upstream stream buffer tests.
- message: length prefix framing, message boundary preservation, too-small
  receive rejection, full/space calculation, blocking, reset; maps to
  upstream message buffer tests.
- completion callbacks / notification-based waiting; maps to callback/ISR
  tests.

## timers

- create/start/stop/reset/change period/delete/active/expiry/name/period/
  id/reload mode, one-shot and auto-reload, backlog catch-up callbacks, timer
  list overflow swap, daemon task command processing, ISR command, pend
  function call, static buffer query; maps to test_timers and upstream timer
  tests.

## port / hardware

- deterministic host port tests exercise scheduling, blocking attempts and
  continuations, queues, event groups, stream/message buffers, notifications,
  timers, and SMP scheduling rules.
- ESP32-S3 port (Xtensa LX7): hardware verification covers startup, task
  spawn, context switch and yield, tick-driven delay/queue timeout/blocked
  notification wake, timer callback dispatch outside the spinlock, self-IPI
  and cross-core IRQ delivery, and concurrent dual-core SMP scheduling. See
  [port.md](port.md) and [gaps.md](gaps.md) for the recorded probes.
- ESP32-C6 port (RISC-V RV32IMAC): hardware probe covers startup, spawn,
  yield, context switch, preemptive tick/time slicing, delayed wake, queues,
  notifications, event groups, stream/message buffers, software timers,
  critical sections, and a 180 s smoke run at 1000 Hz (20/20 checks).
- QEMU RISC-V (ranks 1-12 in `../../docs/qemu-riscv-platforms.md`): each machine
  passes its shared RTOS probe (10-22 checks, or SMP 5-check on virt/sifive_u).
- Coverage note: ESP32-C6 wake was tested from a software-timer callback, not
  a separate hardware peripheral ISR.

## Gate

`blood check`, `blood lint`, `blood test` after each change; review gate in
`docs/reviews/arch-review-N.md`.
