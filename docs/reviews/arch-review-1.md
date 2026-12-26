# Architecture review 1

Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`), via the project
review gate. Scope: pure-Blood FreeRTOS kernel core and tests in this repo;
reference behavior in `~/esp/esp-idf/components/freertos/FreeRTOS-Kernel`.
Reviewer read `/Users/jtally/.blood/default/share/skill/SKILL.md`,
`AGENTS.md`, `docs/architecture.md`, `docs/differences.md`, `docs/gaps.md`,
`docs/freertos-inventory.md`, and the new `.blood` modules.

## Round 1 findings and resolution

| # | Severity | File:line | Finding | Resolution |
|---|---|---|---|---|
| 1 | blocker | `queue.blood:438` (`receive_from_isr`) | ISR receive popped item into an out parameter the caller never saw, dropping the item. | Returns `(i32, Option<T>, bool)`; test `queue ISR receive returns item and ISR woken flag is call-local`. |
| 2 | high | `scheduler.blood:1657` (`priority_disinherit`) | Always re-added holder to ready list even if it was blocked/suspended. | Re-adds only when the holder was in a ready list; test `priority disinherit does not ready a blocked holder`. |
| 3 | high | `timers.blood:208` (`TimerService.send_command`) | Used blocking `Queue.send_attempt` and returned `PD_FAIL` after the kernel had queued a block. | Convenience sends use `Queue.try_send`; added `generic_command_attempt` and `*_attempt` timer command methods returning `Blocked` continuation; tests. |
| 4 | high (verify) | `timers.blood:446` (`reload_timer`) | Suspected duplicate callback on auto-reload backlog. | Verified against `timers.c` `prvReloadTimer`/`prvProcessExpiredTimer`: one callback per missed expiry in the loop plus one for the processed expiry is exact reference behavior. Existing backlog test asserts 3 callbacks for two expiries plus prior expiry; clarified comment. Not a defect. |
| 5 | high | `timers.blood:340-384, 497` (`pending_calls`) | Pended-callback slots grew without bound and were not freed on failed send. | Added `used` flag and slot allocator/free on failed send and after invocation; test `timer command queue full does not block and pended slots reuse`. |
| 6 | medium | `queue.blood`, `event_groups.blood`, `stream_buffer.blood` | ISR `woken` flags read global `yield_pending`, including unrelated pending yields. | Queue/event-group/stream paths now use call-local return values (`remove_from_event_list`, `queue_set_notify`, `NotifyIsrResult.woken`); tests with `k.missed_yield()` for queues, queue sets, stream ISR send/receive/completion. |
| 7 | medium | `timers.blood:254, 296, 331` | `assert new_period > 0` after writing the period. | Asserts moved before mutation in task/ISR/process paths. |
| 8 | medium | `queue.blood:596` (`give_from_isr`) | ISR semaphore give did not notify queue set. | Notifies set when member of a set; test `queue set semaphore ISR give notifies set and woken is call-local`. |
| 9 | medium | `scheduler.blood:1432` (`step_tick`) | Asked to verify pended-tick boundary behavior. | Verified against `tasks.c` `vTaskStepTick`: exact match (pended tick + jump-1 at `next_task_unblock_time`); clarified comment and added test `step tick boundary defers unblock to resume all`. No difference needed. |
| 10 | medium | `scheduler.blood:1992, 2008` | Notification wait retry could restart full timeout. | Added `notify_wait_finish`/`notify_take_finish` for resumed waits; documented in differences/API map and tested. |
| 11 | low | multiple | Dead/confusing code: empty block, unused stream locals, redundant branch, method/field name `yield_pending` collision, redundant reset branch. | Removed/cleaned; renamed method to `yield_pending_core`. Blood `let` is mutable by default per skill file (no `let mut` issue). |
| 12 | low | tests | Missing tests for ISR receive, blocked holder, callback count. | Added all three plus step-tick, timer queue/slot, ISR woken pollution, queue-set ISR give, and notification finish tests (66 total). |

## Round 2 follow-up findings and resolution

| # | Severity | File:line | Finding | Resolution |
|---|---|---|---|---|
| A | medium | `timers.blood:208-213` | Convenience timer calls ignore `ticks_to_wait`, not documented clearly. | Documented in `docs/differences.md` item 12 and `docs/api-map.md`: convenience calls are nonblocking; `*_attempt`/`generic_command_attempt` provide the blocking wait behavior. |
| B | medium | `stream_buffer.blood:506, 517` | Completion ISR paths still read global `yield_pending`. | Both now use `notify_task_from_isr(...).woken`; test `stream completion from ISR uses call-local wake flag`. |
| C | low | `docs/reviews` | Review record missing. | This file. |

## Verdict

Initial verdict: needs changes (findings 1-12).
Follow-up verdict: no blocker or high remains; A, B, C resolved.
Final gate at review close: `blood check` ok, `blood lint` 0 findings,
`blood test` 66 passed, `blood build` ok.
Final verdict: **pass**.
