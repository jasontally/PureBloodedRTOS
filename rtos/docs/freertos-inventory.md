# FreeRTOS reference inventory

Reference: ESP-IDF FreeRTOS-Kernel V10.5.1 (ESP-IDF SMP modified),
[FreeRTOS-Kernel](https://github.com/espressif/esp-idf/tree/master/components/freertos/FreeRTOS-Kernel)
and [components/freertos](https://github.com/espressif/esp-idf/tree/master/components/freertos).
This is a behavior inventory, not copied source.

## Files and sizes (lines)

- `tasks.c` 6483, `queue.c` 3421, `stream_buffer.c` 1508, `timers.c` 1213,
  `event_groups.c` 851, `list.c` 230.
- `portable/xtensa/port.c` 690, `portasm.S` 762, `xtensa_init.c` 62,
  `xtensa_overlay_os_hook.c` 77.
- ESP-IDF wrapper: `port_common.c`, `port_systick.c`, `app_startup.c`,
  `esp_additions/` (IDF API additions, heap caps wrappers, arch config).
- Tests: `test_apps/freertos/kernel/{tasks,queue,event_groups,stream_buffer,
  timers}`, `port/`, `misc/`, `performance/`, plus upstream FreeRTOS kernel
  tests (tasks, queue, event groups, stream/message buffer, timers,
  notifications, dynamic/static).

## Core types and configuration

- `BaseType_t` i32, `UBaseType_t` u32, `TickType_t` u32 (16-bit disabled),
  `StackType_t` u32 on Xtensa, `EventBits_t` u32, `configMAX_PRIORITIES = 25`,
  `configTICK_RATE_HZ = CONFIG_FREERTOS_HZ` (1000 in IDF tests),
  `configNUMBER_OF_CORES` 1 or 2, `configUSE_PREEMPTION = 1`,
  `configUSE_TIME_SLICING = 1`, `configUSE_16_BIT_TICKS = 0`,
  `configMAX_TASK_NAME_LEN` configurable (17 in tests), notification entries
  configurable, static + dynamic allocation enabled, mutex/recursive/counting
  semaphores/queue sets/timers/task notifications enabled, trace facility and
  queue registry optional.
- Return/status codes: `pdTRUE=1`, `pdFALSE=0`, `pdPASS=1`, `pdFAIL=0`,
  `errQUEUE_EMPTY=0`, `errQUEUE_FULL=0`,
  `errCOULD_NOT_ALLOCATE_REQUIRED_MEMORY=-1`, `errQUEUE_BLOCKED=-4`,
  `errQUEUE_YIELD=-5`; `portMAX_DELAY = UINT32_MAX`; `pdMS_TO_TICKS` truncating
  conversion.
- Task states (`eTaskState`): running, ready, blocked, suspended, deleted,
  invalid. Scheduler states: not started, running, suspended.
- Notification actions: no action, set bits (no overwrite / overwrite),
  increment. Notification wait states: not waiting, waiting notification,
  notified.

## Lists (`list.c`)

- `List_t` header (`uxNumberOfItems`, index pointer, end marker with sentinel
  value `portMAX_DELAY`), `ListItem_t` (`xItemValue`, next/prev, owner).
- `vListInitialise`, `vListInitialiseItem`, `vListInsert` (ascending value,
  end marker for max), `vListInsertEnd`, `uListRemove` O(1), `listGET_OWNER_OF_NEXT_ENTRY`
  round-robin index advancement. Integrity-check bytes optional.

## Tasks and scheduler (`tasks.c`)

Data/state:

- TCB: top of stack (first field), state item, event item, priority, stack
  base, name, core id (SMP), end of stack, critical nesting (port), trace
  numbers, base priority, mutexes held, task tag, TLS pointers, run-time
  counter, TLS block, notification array values/states, static flag, delay
  aborted flag, errno.
- Global state: per-core current TCB, ready lists per priority, delayed list 1
  and 2 with current/overflow pointers, pending ready list per core, tasks
  waiting termination, deleted count, suspended task list, current tick
  count, top ready priority, scheduler running, pended ticks, yield pending,
  overflow count, task number, next unblock time, idle task handle per core,
  scheduler suspended count per core, kernel lock, switched-in time/run time,
  queue/event/timer/stream locks in their modules.

Operations and rules:

- Create (`xTaskCreate`, static, pinned-to-core, restricted/MPU): validate name
  length copy/truncate, priority clamp to max-1, initialize state/event items
  with event value `max_priorities - priority`, allocate stack/TCB, initialize
  stack frame via port, initialize notification states to not-waiting,
  suspend scheduler internally while adding to ready list, increase task
  count, set scheduler running when first task created? (reference initializes
  lists on first task, starts idle tasks in `vTaskStartScheduler`), yield if
  new task higher priority than current. Failure returns error/NULL.
- Scheduler start: create idle task(s), optional timer service task, set
  scheduler running, enable tick, start first task via port; end scheduler
  stops tick and port.
- Delay/delay-until: subtract elapsed, add current task to delayed list with
  wake time `xTickCount + ticks`, if scheduler suspended/unstarted behavior
  per reference; infinite delay uses `portMAX_DELAY` (block forever even
  across tick wrap because no wake tick matches when `xTimeToWake` overflows
  or equals max); yield.
- Place on event list (sorted by priority via event value) and delayed list;
  restricted/ordered versions; remove from event list (unblock, clear event
  item, if scheduler suspended move to pending ready list; else add to ready
  list and report yield if priority >= current depending on path);
  unordered event list (value holds subsystem bits in high byte, used by
  event groups/stream buffers/notifications).
- Tick increment: if scheduler suspended increment pended ticks and return; if
  overflow swap delayed/overflow lists and increment overflow count; if
  next unblock time reached, drain all delayed tasks due, removing from event
  list if present, adding to ready list, updating yield request; time
  slicing (if enabled and current priority has another ready task) sets yield;
  call tick hook.
- Tick catch-up / step tick / other-core tick (SMP): step tick advances while
  scheduler suspended without unblocking; catch-up suspends scheduler, adds
  ticks, resumes; other cores handle pending yields only on core 0 tick.
- Switch context: select highest ready priority; round-robin remove+insert_end
  current at head of ready list if time slicing; SMP selects highest priority
  task compatible with core and not running on other core; update current TCB.
- Delete: if deleting current, remove from ready list, add to termination
  list, count deleted, yield if scheduler running else decrement task count
  directly; external delete removes from any state list/event list, removes
  from delayed/suspended/termination handling, decrement count, yield if
  target higher priority; idle task frees terminated TCBs and decrements
  cleanup count.
- Suspend/resume: current suspend removes from ready list, adds to suspended
  list, yields; external suspend removes from ready/delayed/event/pending
  lists, handles already-suspended, yields if target was ready higher/equal;
  resume removes from suspended/event/delayed lists, adds ready, yields if
  target priority higher than current; resume-from-ISR returns whether switch
  required; `xTaskAbortDelay` removes from delayed list, event list if any,
  marks delay aborted, adds ready, returns fail if not delayed.
- Priority set/get: clamp max; if raising current, move within ready lists;
  if lowering current, disinherit? update base priority, recompute inherited
  priority if mutexes held? yields if needed; target on ready list moves list.
- Timeout check: `vTaskSetTimeOutState`, `xTaskCheckForTimeOut` counts tick
  wraps (comparison of tick counts) and updates remaining wait using elapsed
  ticks, returns true if expired; zero ticks never blocks.
- Suspend all/resume all: nesting count per core; resume all moves pending
  ready tasks, unblocks delayed tasks due during suspension by pended ticks,
  re-enables preemption and yields if higher-priority ready task; returns
  whether yield/switch occurred.
- Idle task: loop calls idle hook, checks terminated tasks, yields to equal
  priority ready tasks when configured, low-power tickless path hook.
- Task info/utility APIs: current handle, number of tasks, name, handle by
  name, stack high-water mark and start, state, task number/user number,
  application tag and hook call, TLS pointers (+ deletion callback), static
  buffers query, system state snapshot, trace facility info, run-time stats,
  task list formatting, core id, idle task handle per core, current task per
  core, `vTaskStepTick`, `xTaskCatchUpTicks`, `xTaskGetTickCount[FromISR]`,
  `xTaskGetSchedulerState`, critical nesting enter/exit, missed yield,
  `eTaskConfirmSleepModeStatus`.
- Notifications: array entries; generic notify (target, index, value, action,
  previous value) and ISR variant returning woken flag; notify wait/ISR wait
  with clear-on-entry/exit masks and timeout, state clear, value clear;
  notify give/take (counting semantics with clear count on exit option);
  unblocking behavior depends on wait state and action; index validation.
- Priority inheritance: `xTaskPriorityInherit`, `xTaskPriorityDisinherit`,
  `vTaskPriorityDisinheritAfterTimeout` adjust holder priority/base priority
  and mutex held counts, moving current task ready list positions when needed.

## Queues, semaphores, mutexes, queue sets (`queue.c`)

- Queue struct: head/write/read/tail pointers, length, item size, messages
  waiting, waiting-to-send/receive lists, queue type (base, mutex, counting,
  binary, recursive), static flag, queue number/type trace, lock, optional
  queue set container, ISR lock counts (`cRxLock`, `cTxLock`).
- Create/reset: length >= 1, overflow checks, item size 0 for semaphores uses
  head = queue address; reset empties, sets read/write pointers, unlock counts,
  initializes lists, and if not new unblocks a waiting sender.
- Send (back/front/overwrite): assert item pointer/overwrite only length 1;
  if space or overwrite, copy data (overwrite discards oldest), increment
  messages, in ISR lock queue/update lock counts and unlock; if waiting
  receive list nonempty, remove/unblock task; if full and wait>0 check timeout
  then block on send list/delay; return pass/fail; send-to-front only valid
  base queue (assembly ordering); ISR variant returns woken flag; give-from-ISR
  special path for item size 0.
- Receive/peek: if messages, copy out (peek does not remove/advance), wake a
  waiting sender; if empty and wait>0 check timeout/block on receive list;
  ISR versions lock queue, update RxLock and wake tasks if unlocked; peek has
  no semaphore.
- Semaphore take (item size 0): counting/binary/mutex behavior; mutex checks
  holder (recursive mutex holder increments recursive count and returns pass
  without consuming), priority inheritance on contention, timeout
  disinheritance after timeout; give: mutex checks holder, disinherits and
  gives; binary/counting give caps at length and wakes waiting taker; ISR give.
- Mutex holder query (task/ISR), recursive give/take counts, create mutex and
  recursive mutex (initial count 1), counting semaphore max/initial count,
  binary removed? (macro uses create counting 1,1 and take at start? In
  ESP-IDF `xSemaphoreCreateBinary` creates counting max 1 initial 0? check
  reference; Blood matches reference implementation).
- Queue delete: remove registry, delete lists? (reference leaves lists to
  caller/asserts empty or removes pending tasks?), free storage.
- Queue registry: add/register name, lookup, unregister, max size config.
- Queue sets: create set as queue with item size pointer, add/remove member
  queue (checks set/member state, queue length vs set length, no queue sets
  of queues, mutex/semaphore allowed), notify container on send, select from
  set with timeout (receives member handle from set queue), select from ISR.
- Locked queue handling (`prvUnlockQueue`): if RxLock/TxLock positive and lock
  counts were set, wake waiting tasks after ISR activity when unlocked.

## Event groups (`event_groups.c`)

- 32-bit bits with top 8 bits reserved for control value in event list item
  (clear-on-exit, unblocked-due-to-set, wait-for-all). Create sets bits 0 and
  initializes waiting list.
- Set bits: under critical section, OR bits, walk waiting list, test wait
  condition (any/all); clear bits for exiting tasks according to
  clear-on-exit when unblocked due to set; wake matching tasks with
  `vTaskRemoveFromUnorderedEventList` setting control bits and value;
  `xEventGroupSetBitsFromISR` pends? (reference queues a daemon message or
  directly sets under ISR critical section; check source behavior), returns
  bits before set.
- Wait bits: test condition immediately if bits match; clear bits on exit if
  requested; if timeout 0 return current bits; else place on unordered event
  list with wait-for-all/clear-on-exit/control bits and timeout; on wake
  return bits with control bits removed; on timeout return current bits.
- Sync: set bits then check all rendezvous bits now present; if so return
  original|set and clear wait bits, else block with clear-on-exit+wait-all;
  on wake clear bits; returns bits before clearing.
- Clear bits / clear bits from ISR; delete group; query static buffer;
  get/set event group number.

## Stream and message buffers (`stream_buffer.c`)

- Byte ring with `xTail`, `xHead`, `xLength`, trigger level (0 normalized to
  1, <= buffer size), one waiting-to-receive task handle, one waiting-to-send
  task handle, buffer pointer, flags (message buffer, static), optional
  send/receive completed callbacks.
- Space available exposes `xLength - 1` maximum (one byte kept free); bytes
  available = head-tail modulo length; reset reinitializes indices/lists and
  clears waiting tasks.
- Send: max space check; message buffer requires room for length prefix plus
  data, rejects if data length > space or length prefix overflow; copies data
  (possibly split at end), writes prefix for message buffers, marks head only
  after complete write; if message buffer and send succeeded, notifies waiting
  receiver; for stream buffer, if bytes-in-buffer reaches trigger level and a
  receiver waits, notifies; if space 0 or partial send in blocking API, wait
  on send completion with timeout, then retry; ISR send updates waiting task
  and returns bytes sent, setting higher-priority-woken via port macro.
- Receive: message buffer reads length prefix, if not enough bytes in buffer
  waits for more; if caller's buffer smaller than message, does not consume
  and returns 0 (assert/return behavior); stream copies up to available and
  requested; notifies waiting sender after consuming; blocking receive waits
  until trigger level reached (stream) or a complete message (message buffer)
  with timeout; ISR receive; `xStreamBufferReceiveCompletedFromISR` /
  send-completed hooks for DMA callbacks; bytes available/space/next
  message length/is full/reset/delete/static buffers.
- Blocking completion uses direct task notification (no queue): callback macro
  `sbSEND_COMPLETED`/`sbRECEIVE_COMPLETED` sets notification value and unblocks
  the waiting task via notification API, then clears waiting handle safely.

## Timers (`timers.c`)

- Timer struct: name, list item, period ticks (>0 asserted), timer ID pointer,
  callback, trace number, status bits (active, statically allocated,
  autoreload). Command message: message ID and union of timer parameter
  (message value, timer pointer) or callback parameter (function, param1,
  param2). Command IDs: activate, change period, reset, deactivate, stop,
  delete, command from ISR variants, pend function call (+ ISR), first-from-ISR
  boundary.
- Two active/overflow timer list pairs sorted by expiry; timer service task
  blocks on timer queue until next expiry or command; `prvProcessExpiredTimer`
  handles reload backlog by calling callback for each missed reload, removing
  one-shot timers; `prvSwitchTimerLists` on tick overflow expires remaining
  timers; `prvSampleTimeNow` detects overflow (and switches lists).
- Commands processed by daemon: activate/change period/reset insert or reset
  timer, deactivate/stop/delete remove if active, delete resets status and
  frees; pend function call stores callback/params in daemon list and executes
  after timer processing; ISR commands sent without waiting and return queue
  send result; `xTimerGenericCommand` uses no-delay when scheduler not
  running, wait otherwise.
- APIs: create/create static, create timer task, generic command and
  convenience macros (start/stop/reset/change period/delete/is active, command
  from ISR), get timer daemon task handle, get/set period, set/get reload
  mode (both BaseType and UBaseType), get expiry time, get name, get timer ID,
  set timer ID, pend function call, get static buffer, timer task memory
  callbacks.
- Callback runs in timer service task context; timer commands serialized
  through the queue; timer callbacks may call timer APIs (send commands).

## ESP32-S3 port (`portable/xtensa` + IDF wrapper)

- Xtensa LX7 windowed ABI (`-mcpu=esp32s3`), 16-byte stack alignment,
  `portBYTE_ALIGNMENT=16`. `portSTACK_GROWTH` negative.
- Port state per core: scheduler running flag, interrupt nesting count,
  critical nesting count, old interrupt state, startup-done flag,
  `pxCurrentTCBs[core]`, `port_switch_flag[core]`, ISR stack per core
  (`port_IntStack[core][configISR_STACK_SIZE]`).
- Stack initialization per task: CPSA save area (if coprocessors), TLS area
  (`.tdata` copy + `.tbss` zero, THREADPTR register value calculated with
  Xtensa 8-byte TCB alignment), interrupt entry stack frame (XtExcFrame:
  a0=0, a1 top, exit=`_xt_user_exit`, pc=task wrapper/entry, ps=UM|EXCM|WOE|
  CALLINC(1), args in a6/a7 for windowed or a2/a3 for call0, THREADPTR in
  extended frame). Task wrapper calls entry and aborts if task returns.
- Scheduler start: disable interrupts, initialize coprocessor management,
  setup tick (CCOUNT comparator or SYSTIMER alarms per config), mark core
  running, window spill, call0 `_frxt_dispatch`.
- Interrupt entry (`_frxt_int_enter`): save a12/a13, call0 context save
  (`_xt_context_save`), per-core incremental nesting; on outermost interrupt
  save current task SP to TCB (top of stack field) and switch SP to per-core
  ISR stack top (with optional FPU CPENABLE save for FPU-in-ISR).
- Interrupt exit (`_frxt_int_exit`): lock out interrupts, decrement nesting;
  if not nested/switch flag set, tail-call dispatch, else restore context and
  return via exit dispatcher. Windowed ABI defers switch to stack unwind.
- Dispatcher (`_frxt_dispatch`): call `vTaskSwitchContext`, load new TCB, set
  SP to new top of stack, store new current; depending on frame type restore
  solicited (minimal: threadptr, PS, a0/pc, callee-saved for call0) or
  interrupt (CPENABLE restore from CPSA, `_xt_context_restore`, exit
  dispatcher) context.
- Solicited yield (`vPortYield`): allocate solicited frame, save PS/a0/
  THREADPTR/window state (spill via HAL), mask interrupts to EXCM level, save
  coprocessor callee-saved state, save SP into current TCB, clear CPENABLE,
  dispatch.
- Interrupt yield (`vPortYieldFromInt`): save CPENABLE to CPSA, clear
  CPENABLE, dispatch (call0) or return for windowed unwind.
- Tick interrupt: CCOUNT compare set to old compare + divisor, catch up
  ticks while CCOUNT - old compare > divisor, call `xPortSysTickHandler`
  (IDF tick hook, core 0 `xTaskIncrementTick`, other cores
  `xTaskIncrementTickOtherCores`, yield from ISR if requested); SYSTIMER
  implementation uses periodic alarm per core with shift by half period for
  second core, catches up missed interrupts.
- Critical sections: platform spinlocks (`portMUX_TYPE`) with timeout,
  interrupt mask save/restore, per-core nesting and old interrupt level;
  compliance variants abort if called from ISR; per-object spinlocks
  (kernel, queue, event group, stream buffer, timer, queue registry).
- Cross-core yield via `esp_crosscore_int_send_yield(core)`; core id via
  `xPortGetCoreID`; interrupt nesting query `xPortInIsrContext`;
  `xPortInterruptedFromISRContext`; coprocessor save/restore/release per
  task; stack overflow watchpoint; TLS deletion callbacks; run-time counter
  from esp_timer or CCOUNT; end scheduler aborts.
- IDF additions: pinned-to-core task create/static, stack caps variants,
  OOM behavior, task core id, idle/current task per core, stack start,
  application task tag hooks, TLS pointer + deletion callback, memory-caps
  create/delete wrappers for tasks/queues/semaphores/stream buffers/event
  groups/timers, `esp_vApplicationTickHook`, idle hook dispatch, tickless
  idle integration, pre-deletion hook, `vPortAssertIfInISR`, spinlock tests,
  tasks snapshot/debug helpers, newlib reentrancy/TLS block and C runtime
  support (IDF-specific integration; see differences).

## ESP-IDF/upstream test coverage targets

- tasks: priority scheduling (single + SMP), preemption/yield, yield sequence
  and scheduler suspension, round-robin, suspend/resume (same/other core, self,
  ISR), delete (self/external/blocked), delay and delay-until accuracy,
  priorities get/set, notifications (single/multiple indexes, ISR, wait/take/
  action modes, clear), `eTaskGetState`, `vTaskSuspendAll/xTaskResumeAll`,
  hooks (idle, tick, pre-deletion, task tag), task utilities (handle lookup,
  abort delay, stack high-water mark, system state/trace, task number,
  PSRAM/caps OOM), `xTaskCreate` static/dynamic, main task, tickless idle,
  PSRAM/task with caps, scheduling count/order.
- queue: generic send/receive/peek/front/overwrite, ISR variants, timeout and
  blocking, queue sets, mutexes (priority inheritance, recursive, timeout
  disinherit, holder query), binary/counting semaphores, registry/debug
  functions, backported static getters.
- event groups: wait bits any/all/timeout/clear-on-exit, sync, set/clear from
  task/ISR, bit encoding/returns, delete.
- stream/message buffers: single-byte send/receive tasks, trigger levels,
  partial/zero/timeout sends and receives, message boundaries and too-small
  buffer, reset/delete/spaces/bytes/next-length queries, ISR send/receive,
  callbacks, completion notification.
- timers: create/start/stop/reset/change period/delete/active/expiry/period/
  id/name, one-shot and auto-reload, backlog catch-up, daemon task commands,
  ISR commands, pend function call, timer task priority/queue, static buffers.
- port: context save clobber, FPU in ISR/task/watermark, PIE in task/watermark,
  high-loop/DSP in task, loadstore handler, lcount ISR, spinlocks, thread
  local storage, task snapshot, ISR context detection, TLSP deletion
  callback, stack watchpoint, interrupt latency/scheduling performance,
  tickless idle, newlib reentrant, IDF additions, task tags.
