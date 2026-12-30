# FreeRTOS API to Blood mapping

Blood has no numeric type aliases: `BaseType` is `i32`,
`UBaseType`/`TickType`/`EventBits`/handles are `u32` (timer handles are
`u32`; timer IDs are `u64`), and `0` means absent/NULL where FreeRTOS uses
NULL or a null handle. Task APIs that accept NULL for the current task
accept `0`; resume/delete may pass `0` only where FreeRTOS allows the current
task. Blocking calls expose an `*_attempt` step returning `Blocked` plus a
continuation; the port switches and retries/finishes. `*_try`/`*_now` are
zero-timeout/nonblocking helpers.

## Lists

| FreeRTOS | Blood |
|---|---|
| `vListInitialise` / `vListInitialiseItem` | `Kernel.list_new`, `Kernel.timer_node_new` / `Kernel.alloc_owner_node` (nodes owned by task/timer) |
| `vListInsert` / `vListInsertEnd` | `Kernel.list_insert` / `Kernel.list_insert_end` |
| `uListRemove` | `Kernel.list_remove_node` |
| `listGET_OWNER_OF_NEXT_ENTRY` | `Kernel.list_next_owner` |
| `listGET_HEAD_ENTRY` / item value/owner | `Kernel.list_head`, `Kernel.node_value`, `Kernel.node_owner` |

## Tasks and scheduler

| FreeRTOS | Blood |
|---|---|
| `xTaskCreate` / `xTaskCreateStatic` | `Kernel.create_task` / `Kernel.create_task_static` |
| `xTaskCreatePinnedToCore` / static | same with `core_id` (`TSK_NO_AFFINITY` or 0/1) |
| `vTaskStartScheduler` / `vTaskEndScheduler` | `Kernel.start_scheduler` (creates idle tasks) / `Kernel.end_scheduler` |
| `vTaskDelay` / `xTaskDelayUntil` | `Kernel.delay` / `Kernel.delay_until` |
| `vTaskSuspend` / `vTaskResume` / `xTaskResumeFromISR` | `Kernel.suspend_task` / `Kernel.resume_task` / `Kernel.resume_from_isr` |
| `vTaskDelete` | `Kernel.delete_task` (self-delete deferred to `Kernel.reap_terminated`/`idle_step`) |
| `vTaskSuspendAll` / `xTaskResumeAll` | `Kernel.suspend_all` / `Kernel.resume_all` |
| `xTaskIncrementTick` / other cores | `Kernel.tick_increment` (`active_core` 0 increments; other cores take other-core path) |
| `vTaskStepTick` / `xTaskCatchUpTicks` | `Kernel.step_tick` / `Kernel.catch_up_ticks` |
| `xTaskGetTickCount` / FromISR | `Kernel.tick_count` / `Kernel.tick_count_from_isr` |
| `vTaskSwitchContext` | `Kernel.switch_context(core)` |
| `uxTaskPriorityGet` / `vTaskPrioritySet` | `Kernel.task_priority` / `Kernel.set_priority` |
| `eTaskGetState` | `Kernel.task_state` |
| `uxTaskGetNumberOfTasks` | `Kernel.number_of_tasks` |
| `pcTaskGetName` / `xTaskGetHandle` | `Kernel.task_name` / `Kernel.task_handle_from_name` |
| `xTaskGetCurrentTaskHandle` / per core | `Kernel.current_task` / `Kernel.current_task_on_core` |
| `xTaskGetIdleTaskHandle` / per core | `Kernel.idle_task_handle(core)` |
| `xTaskGetSchedulerState` | `Kernel.scheduler_state` |
| `xTaskGetCoreID` | `Kernel.task_core_id` |
| `vTaskSetTimeOutState` / `xTaskCheckForTimeOut` | `Kernel.set_timeout_state` / `Kernel.check_for_timeout` |
| `xTaskAbortDelay` | `Kernel.abort_delay` |
| `vTaskEnterCritical` / `vTaskExitCritical` | `Kernel.enter_critical` / `Kernel.exit_critical` |
| `xTaskGetApplicationTaskTag` / `vTaskSetApplicationTaskTag` | `Kernel.get_task_application_tag` / `Kernel.set_task_application_tag` (+ clear, call hook) |
| `vTaskSetThreadLocalStoragePointer` / get | `Kernel.set_tls_pointer` / `Kernel.get_tls_pointer` (+ `set_tls_pointer_and_del_callback`) |
| `uxTaskGetStackHighWaterMark` / `xTaskGetStackStart` | `Kernel.task_stack_high_water_mark` / `Kernel.task_stack_start` (port-fed stack metadata) |
| `uxTaskGetSystemState` / `vTaskGetInfo` | `Kernel.task_get_system_state` / `Kernel.task_get_info` (`TaskStatus`) |
| `vTaskList` | `Kernel.task_list` |
| `vTaskMissedYield` | `Kernel.missed_yield` |
| `eTaskConfirmSleepModeStatus` | `Kernel.sleep_mode_status` |
| `xTaskCallApplicationTaskHook` | `Kernel.call_task_application_hook` |
| `vApplicationGetIdleTaskMemory` etc. | not needed (Blood allocation; see differences) |
| task notifications (`xTaskNotify*`, `xTaskNotifyWait`, `ulTaskNotifyTake`, clear) | `Kernel.notify_task`, `notify_task_from_isr`, `notify_give`, `notify_give_from_isr`, `notify_wait_attempt` + `notify_wait_finish`, `notify_take_attempt` + `notify_take_finish`, `notify_state_clear`, `notify_value_clear` |
| priority inheritance helpers | `Kernel.priority_inherit`, `priority_disinherit`, `priority_disinherit_after_timeout`, `increment_mutexes_held` |
| idle task body | `Kernel.idle_step` (reaps terminated, idle hook, idle yield) |

## Queues, semaphores, mutexes, queue sets

| FreeRTOS | Blood |
|---|---|
| `xQueueCreate` / static | `Queue.new<T>(k, length)` / `Queue.new_static<T>` |
| `xQueueSend` / `xQueueSendToBack` / `ToFront` / `Overwrite` | `Queue.send_attempt` with `.Back`/`.Front`/`.Overwrite` or `Queue.try_send` |
| `xQueueReceive` / `xQueuePeek` | `Queue.receive_attempt` / `Queue.peek_attempt` (+ `try_*`) |
| `xQueueSendFromISR` / `ReceiveFromISR` / `PeekFromISR` | `Queue.send_from_isr` / `receive_from_isr` (returns `(status, Option<T>, woken)`) / `peek_from_isr` |
| `uxQueueMessagesWaiting` / spaces | `Queue.messages_waiting` / `spaces_available` (+ from-ISR variants) |
| `xQueueReset` | `Queue.reset` |
| `xQueueIsQueueEmptyFromISR` / full | `Queue.is_empty_from_isr` / `is_full_from_isr` |
| `vQueueAddToRegistry` / `pcQueueGetName` | `Queue.registry_add` / `registry_name` |
| `uxQueueGetQueueNumber` / set / type | `Queue.queue_number` / `set_queue_number` / `queue_type` |
| `xQueueCreateMutex` / recursive/static | `Queue.new_mutex`, `new_mutex_static`, `new_recursive_mutex`, `new_recursive_mutex_static` (all `Queue<()>`) |
| `xSemaphoreCreateBinary` / static | `Queue.new_binary` / `new_binary_static` |
| `xSemaphoreCreateCounting` / static | `Queue.new_counting(k, max, initial)` / `new_counting_static` |
| `xSemaphoreTake` / Give / GiveFromISR | `Queue.take_attempt`/`take_try`, `give`, `give_from_isr` |
| `xQueueTakeMutexRecursive` / GiveMutexRecursive | `Queue.take_recursive_attempt`/`take_recursive_try`, `give_recursive` |
| `xQueueGetMutexHolder` / FromISR | `Queue.mutex_holder` |
| `xQueueCreateSet` | `QueueSet.new(k, length)` |
| queue set member id / membership | `Queue.id`, `Queue.member_set_id`, `Queue.assign_queue_set_id` |
| `xQueueAddToSet` / `xQueueRemoveFromSet` | `Queue.add_to_set` / `Queue.remove_from_set` |
| `xQueueSelectFromSet` / FromISR | `QueueSet.select_attempt`/`select_from_set_now`, `select_from_set_from_isr` |
| queue set notify | `Kernel.queue_set_notify` (called by member sends/gives) |

## Event groups

| FreeRTOS | Blood |
|---|---|
| `xEventGroupCreate` / static | `EventGroup.new(mut k)` / `new_static` |
| `xEventGroupSetBits` / FromISR | `EventGroup.set_bits` / `set_bits_from_isr` |
| `xEventGroupClearBits` / FromISR | `EventGroup.clear_bits` / `clear_bits_from_isr` |
| `xEventGroupGetBits` / FromISR | `EventGroup.bits` / `bits_from_isr` |
| `xEventGroupWaitBits` | `wait_bits_attempt` + `wait_bits_finish` (+ `wait_bits_now`) |
| `xEventGroupSync` | `sync_attempt` + `sync_finish` (+ `sync_now`) |
| `vEventGroupDelete` | `EventGroup.delete` |
| `uxEventGroupGetNumber` / set | `EventGroup.event_group_number` / `set_event_group_number` |

## Stream and message buffers

| FreeRTOS | Blood |
|---|---|
| `xStreamBufferCreate` / static | `StreamBuffer.new(capacity, trigger)` / `new_static` |
| `xMessageBufferCreate` / static | `MessageBuffer.new(capacity, trigger)` / `new_static` |
| `xStreamBufferSend` | `StreamBuffer.send_attempt(data, ticks, cont)` / `send_now` |
| `xStreamBufferReceive` | `StreamBuffer.receive_attempt(max_bytes, ticks, cont)` / `receive_now` |
| `xStreamBufferSendFromISR` / ReceiveFromISR | `StreamBuffer.send_from_isr` / `receive_from_isr(sb, k, mut out)` (ISR receive writes caller slice, no allocation) |
| `xStreamBufferBytesAvailable` / SpacesAvailable | `bytes_available` / `spaces_available` |
| `xStreamBufferIsEmpty` / IsFull | `is_empty` / `is_full` |
| `xStreamBufferSetTriggerLevel` | `set_trigger_level` / `trigger_level` |
| `xStreamBufferReset` | `reset` |
| `xStreamBufferNextMessageLengthBytes` | `next_message_length_bytes` |
| `vStreamBufferDelete` | `delete` |
| `xStreamBufferSendCompletedFromISR` / ReceiveCompletedFromISR | `send_completed_from_isr` / `receive_completed_from_isr` |
| trace number/type | `stream_buffer_number`, `set_stream_buffer_number`, `stream_buffer_type` |

## Timers

| FreeRTOS | Blood |
|---|---|
| `xTimerCreate` / static | `TimerService.create_timer` / `create_timer_static` |
| `xTimerCreateTimerTask` | `TimerService.start_daemon` (called around scheduler start) |
| `xTimerStart` / `xTimerReset` / `xTimerStop` / `xTimerChangePeriod` / `xTimerDelete` | `TimerService.start` / `reset` / `stop` / `change_period` / `delete_timer` (nonblocking, `ticks_to_wait` must be 0; blocking port wrappers `timer_*` use `*_attempt`/`generic_command_attempt`) |
| `xTimer*FromISR` | `start_from_isr` / `reset_from_isr` / `stop_from_isr` / `change_period_from_isr` |
| `xTimerPendFunctionCall` / FromISR | `pend_function_call` / `pend_function_call_from_isr` |
| `xTimerIsTimerActive` | `is_timer_active` |
| `xTimerGetPeriod` / `xTimerGetExpiryTime` | `get_period` / `get_expiry_time` |
| `vTimerSetReloadMode` / `xTimerGetReloadMode` | `set_reload_mode` / `get_reload_mode` |
| `pcTimerGetName` / `xTimerGetTimerDaemonTaskHandle` | `get_name` / `daemon_task_handle` |
| `pvTimerGetTimerID` / `vTimerSetTimerID` | `get_timer_id` / `set_timer_id` |
| `uxTimerGetTimerNumber` / set | `get_timer_number` / `set_timer_number` |
| `xTimerGetStaticBuffer` | `get_static_buffer` |
| timer daemon task processing | `TimerService.process` / `next_wait` |
