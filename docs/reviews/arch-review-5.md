# Architecture review 5 — complete PureBloodedRTOS line-by-line release review

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh independent review subagent per
chunk, read-only). Initial review was split into 14 production chunks and 5 test
chunks so every production and test line was read in a bounded session. Follow-up
approval of the fixes is in `arch-review-6.md`.

## Verdict: initially CHANGES REQUESTED (high/medium findings below), all fixed and re-reviewed

No blocker or high finding remains open. Every file and line range in the coverage
matrix below was read by a reviewer; no assigned chunk was truncated or unchecked.

## Coverage matrix (initial review)

| Chunk | Files and line ranges read | Initial verdict |
|---|---|---|
| Production 1 | `package.blood` 1-6, `main.blood` 1-13, `types.blood` 1-160 | CHANGES REQUESTED |
| Production 2 | `event_groups.blood` 1-214, `queue_sets.blood` 1-135 | APPROVE WITH NOTES (provisional C+compile check completed) |
| Production 3 | `stream_buffer.blood` 1-300, `queue.blood` 1-200 | CHANGES REQUESTED |
| Production 4 | `stream_buffer.blood` 301-523, `queue.blood` 201-450 | CHANGES REQUESTED |
| Production 5 | `queue.blood` 451-607, `timers.blood` 1-300 | CHANGES REQUESTED |
| Production 6 | `timers.blood` 301-670 | APPROVE WITH NOTES |
| Production 7 | `scheduler.blood` 1-430 | APPROVE WITH NOTES |
| Production 8 | `scheduler.blood` 431-930 | CHANGES REQUESTED |
| Production 9 | `scheduler.blood` 931-1430 | APPROVE WITH NOTES |
| Production 10 | `scheduler.blood` 1431-1930 | APPROVE WITH NOTES |
| Production 11 | `scheduler.blood` 1931-2149, `port/esp32s3.blood` 1-270 | APPROVE WITH NOTES |
| Production 12 | `port/esp32s3.blood` 271-770 | CHANGES REQUESTED |
| Production 13 | `port/esp32s3.blood` 771-1270 | APPROVE WITH NOTES |
| Production 14 | `port/esp32s3.blood` 1271-1672 | APPROVE WITH NOTES |
| Test 1 | `queue_tests.blood` 1-386, `queue_sets_tests.blood` 1-114 | APPROVE WITH NOTES |
| Test 2 | `scheduler_tests.blood` 1-339, `event_groups_tests.blood` 1-125, `queue_sets_tests.blood` 115-135 | CHANGES REQUESTED |
| Test 3 | `event_groups_tests.blood` 126-158, `timers_tests.blood` 1-312, `task_utils_tests.blood` 1-120 | APPROVE WITH NOTES |
| Test 4 | `task_utils_tests.blood` 121-308, `stream_buffer_tests.blood` 1-265 | CHANGES REQUESTED |

Chunk 2 was approved only after an explicit side-by-side comparison against
`event_groups.c` and `queue.c` and a `blood check` compile pass, as the initial
reviewer required.

## Findings and resolution

### High

| Location | Finding | Resolution |
|---|---|---|
| `timers.blood` `start`/`reset`/`stop`/`change_period`/`delete_timer` | Convenience calls ignored `ticks_to_wait` by doing a nonblocking send. | Convenience calls now require `ticks_to_wait == 0` and trap on nonzero wait; blocking FreeRTOS behavior is driven by `*_attempt`/`generic_command_attempt` and the port `timer_*` wrappers. Documented in `docs/differences.md` and `docs/api-map.md`. |
| `scheduler.blood` `check_for_timeout` | Multicore branch indexed `task_index(cur_task)` when `cur_task == 0`, underflowing u32. | Dead block removed; timeout guard remains `cur_task != 0` before indexing. |
| `queue.blood` `copy_in` | Priority-disenherit yield was lost on an empty queue, including every mutex give. | Yield is now requested whenever disinheritance occurs; regression covered by queue tests. |
| `stream_buffer_tests.blood` / `stream_buffer.blood` | Initial review suspected missing message prefix space; exact-space message buffer behavior had no regression test. | Prefix cost is present (`MESSAGE_LENGTH_BYTES`); added exact-space and one-byte-more message tests. (Initial suspicion was a chunk-boundary false positive.) |
| `stream_buffer.blood` `receive_from_isr` / port wrapper | Allocated a `Vec` while holding the ISR critical section. | ISR receive now writes into a caller-supplied `mut [u8]` via `read_bytes_into`/`begin_read`; port wrapper has the slice signature and no allocation. |

### Medium

| Location | Finding | Resolution |
|---|---|---|
| `types.blood` `Config`, `SleepStatus`, `TaskStatus` | Defaults differed from ESP-IDF (cores 1 vs 2, name length 17 vs 16); `SleepStatus` names did not match `eTaskConfirmSleepModeStatus`; `TaskStatus` lacked `stack_base`. | Defaults corrected, enum renamed to `AbortSleep`/`StandardSleep`/`NoTasksWaitingTimeout`, `stack_base` added and populated. |
| `types.blood` tick conversion | Zero `tick_rate_hz` divided by zero; unused `TASK_RESERVED_NAME_LENGTH`. | Zero rate traps with explicit assert; unused constant removed. |
| `queue.blood` attempt timeouts | Timeout-expiry paths returned without rechecking items/space (send/receive/peek/take and queue-set select). | Recheck at expiry implemented to match FreeRTOS race behavior. |
| `queue.blood` `send_from_isr` | Accepted mutex types and could attempt disinheritance from ISR. | Rejects mutex/recursive mutex; documented. |
| `queue.blood` recursive mutex give | Plain give left `recursive_count` stale. | Mutex release clears recursive count; acquisition resets it; test added. |
| `queue.blood` `Queue.delete` | Unused kernel parameter and unreferenced function. | Removed; registry test updated. |
| `queue.blood` `give_from_isr` / `give` guards | ISR give asserted on free mutex; holder checks were inconsistent. | Holder assertion only when a holder exists; free mutex returns full. Non-owner held-mutex give difference documented. |
| `stream_buffer.blood` | Duplicate message-read logic, duplicate completed helpers, uncapped ISR `required_space`, dead stores. | Shared `begin_read`/`read_bytes_*`, ISR completed calls reuse helpers, stream `required_space` capped with comment, dead stores removed. |
| `timers.blood` pended calls | Unbounded `Vec` push on ISR path; deleted timer could process later START/RESET/CHANGE_PERIOD; stale tick read in port start/reset. | Pended slots preallocated to `timer_queue_length` and reused (Option return on exhaustion); daemon skips non-delete commands on deleted timers; port reads command tick inside the queued lock. |
| `scheduler.blood` list/task guards | Zero handles could underflow; invalid tasks indexed without `task_exists`; `current_number_of_tasks` could underflow; suspicious early-return/timeout blocks. | Zero guards/asserts, task existence guards, decrement guards, dead blocks/wrappers removed, `list_remove_node` returns void. |
| `scheduler.blood` `set_tls_pointer` | Cleared configured delete callbacks contrary to upstream. | Value-only update; callbacks preserved. |
| `scheduler.blood` critical nesting/tag | Invalid task underflow and unguarded tag-from-ISR; unbalanced exit silently ignored. | Guards added; `exit_critical` traps on unbalanced exit (documented deliberate difference). |
| `port/esp32s3.blood` `spawn`/`user_task_entry` | No `id == 0` guard after create; missing-entry task path fell to halt instead of delete/abandon. | Guard returns 0; missing-entry path calls `delete_task(0)` and abandons. |
| `port/esp32s3.blood` start/tick ISR | Tick timer start result unchecked; secondary core double-start allowed; stale commit hash and ISR-safety notes. | Tick start checked/asserted or rolled back; `secondary_started` bitmask guard; stale hash removed; tick hook ISR-safety documented. |
| Test chunks | Tautological assertion, timeout test without wrap values, missing entry-clear mask case, wrong comment, missing exact-space test, ignored `try_send`, weak wake-order test, missing SMP/PI/tick-wrap coverage. | Tests updated/added; full re-review in `arch-review-6.md`. |

### Low/notes handled in the same change

- Added `priv` to hidden helper functions/structs; removed dead wrappers and no-op bindings; corrected comments.
- Initialized/documented runtime counter wrapping (`wrapping_add`/`wrapping_mul`).
- `step_tick`/`catch_up_ticks` add FreeRTOS preconditions/asserts.
- `queue_highest_waiting_priority` moved to the scheduler owner; fallback uses `TSK_IDLE_PRIORITY`.
- List/task core accessors and `place_current_*` now guard zero/invalid handles.
- Port `stream_receive_from_isr` caller-buffer API documented; port timer wrappers block via attempts.
- Timer convenience API nonblocking rule, queue-set full notification drop, deleted timer handling, app-tag noop-vs-NULL, SMP sleep-status idle count, and balanced critical-exit trap documented in `docs/differences.md` / `docs/api-map.md`.

## Checked against reference kernel

- `queue.c`: generic send/receive/peek/ISR paths, recursive mutex give, semaphore take timeout disinheritance, queue set notify conditions.
- `tasks.c`: `xTaskResumeFromISR`, `vTaskStepTick`, `xTaskCatchUpTicks`, timeout wrap arithmetic, `eTaskConfirmSleepModeStatus`, task tag/TLS behavior, critical nesting.
- `event_groups.c`: set/clear/delete/wait/sync control bits and timeout finish.
- `stream_buffer.c`: trigger level, message prefix/length, send/receive wait conditions, ISR receive/completed hooks.
- `timers.c`: command queue wait loop, pended callbacks, reload/insert/expire, daemon wait, ISR command dispatch.
- `list.c`: insert/insert-end/remove/next-owner ordering.

## Finish gate after fixes

Run from `/Users/jtally/blood/PureBloodedRTOS` with
`BLOOD_STD_STORE=/tmp/stdstore-pureblooded`:

- `blood check .` -> `ok: check`
- `blood lint .` -> `ok: 0 lint findings`
- `blood test .` -> `ok listed=0 picked=91 executed=88 passed=91 failed=0 skipped=0 refused=0 cached=3`
