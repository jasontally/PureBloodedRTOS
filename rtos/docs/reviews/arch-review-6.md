# Architecture review 6 — follow-up approval of RTOS review fixes

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh read-only session per chunk).
Every changed production and test range from `arch-review-5.md` was re-read after
the fixes; small post-review edits were rechecked in dedicated final sessions.

## Verdict: APPROVE WITH NOTES (no open high/medium findings)

All high/medium findings from `arch-review-5.md` are fixed. Remaining notes are
low-severity style/verification comments and are closed below or documented.

## Follow-up chunk verdicts

| Follow-up chunk | Files and ranges read | Verdict |
|---|---|---|
| Types/docs | `types.blood` 1-160, `docs/differences.md` 1-164, `docs/api-map.md` 1-132 | APPROVE WITH NOTES |
| Queue 1 | `queue.blood` 1-300, `queue_sets.blood` 1-152 | APPROVE WITH NOTES |
| Queue 2 | `queue.blood` 301-607 | APPROVE WITH NOTES |
| Stream 1 | `stream_buffer.blood` 1-280 | APPROVE WITH NOTES |
| Stream 2 | `stream_buffer.blood` 281-523 | APPROVE WITH NOTES |
| Timers 1 | `timers.blood` 1-350 | APPROVE WITH NOTES |
| Timers 2 | `timers.blood` 351-688 | APPROVE WITH NOTES |
| Scheduler 1 | `scheduler.blood` 1-430 | APPROVE WITH NOTES |
| Scheduler 2 | `scheduler.blood` 431-930 | APPROVE WITH NOTES |
| Scheduler 3 | `scheduler.blood` 931-1440 | APPROVE WITH NOTES |
| Scheduler 4 | `scheduler.blood` 1440-1850 | APPROVE WITH NOTES |
| Scheduler 5 | `scheduler.blood` 1850-2189 | APPROVE WITH NOTES |
| Port 1 | `port/esp32s3.blood` 1-130, 360-680 | APPROVE WITH NOTES |
| Port 2 | `port/esp32s3.blood` 1410-1465, 1580-1696 | APPROVE |
| Test queue | `queue_tests.blood` 1-478 | APPROVE WITH NOTES |
| Test queue-set/scheduler 1 | `queue_sets_tests.blood` 1-153, `scheduler_tests.blood` 1-300 | APPROVE WITH NOTES |
| Test scheduler 2/event/task 1 | `scheduler_tests.blood` 301-413, `event_groups_tests.blood` 1-191, `task_utils_tests.blood` 1-160 | APPROVE WITH NOTES |
| Test task 2/stream | `task_utils_tests.blood` 161-317, `stream_buffer_tests.blood` 1-326 | APPROVE WITH NOTES |
| Test timers | `timers_tests.blood` 1-344 | APPROVE WITH NOTES |
| Docs/types recheck | `types.blood` 78-115, `docs/api-map.md` 1-12/76-85, `docs/differences.md` 38-55/110-180 | APPROVE WITH NOTES |
| Stream/timers/port comments recheck | `stream_buffer.blood` 250-290/450-490, `timers.blood` 350-385, `port/esp32s3.blood` 100-130 | APPROVE WITH NOTES |
| Queue/scheduler guards recheck 1 | `queue.blood` 410-605, `scheduler.blood` 1-120/290-380 | APPROVE WITH NOTES |
| Scheduler guards/comments recheck 2 | `scheduler.blood` 430-545/875-930/1995-2090 | APPROVE WITH NOTES |
| Test comments/timers recheck | `timers_tests.blood` 160-205, `queue_tests.blood` 145-165, `event_groups_tests.blood` 35-52, `task_utils_tests.blood` 38-48 | APPROVE WITH NOTES |
| Queue/scheduler guard final recheck | `queue.blood` 545-606, `scheduler.blood` 310-350/490-510 | APPROVE WITH NOTES |
| Scheduler test/docs final recheck | `scheduler_tests.blood` 38-125, `docs/differences.md` 38-52/134-150 | APPROVE WITH NOTES |
| Final two test edits | `timers_tests.blood` 184-200, `scheduler_tests.blood` 99-106 | APPROVE WITH NOTES |

## Follow-up notes and resolution

| Severity | Location | Note | Resolution |
|---|---|---|---|
| Medium | `docs/api-map.md` vs `docs/differences.md` | Timer callback/id type conflict. | Docs now say callback receives `u32` timer handle and timer id is separate `u64` read with `get_timer_id`. |
| Medium | `queue.blood` `give`/`give_from_isr` | Holder assertions too broad for free mutexes. | Assert only when a holder exists; free mutex returns full. Held non-owner trap documented in `docs/differences.md`. |
| Medium | `scheduler.blood` `sleep_mode_status`/`exit_critical` | Deliberate differences from reference not named. | Comments and `docs/differences.md` now name SMP idle-count subtraction and balanced-exit trap. |
| Medium | `timers_tests.blood` | Queue-full test actually failed at pending-slot exhaustion. | Test now asserts nonblocking `start` returns `PD_FAIL` on full queue and separately checks slot exhaustion; comments corrected. |
| Medium | `scheduler.blood` list/accessor guards | Zero/invalid handles and core bounds. | Added asserts/guards for list nodes/anchors, current task, core bounds, config core/priority limits. |
| Low | `queue.blood` | Duplicate empty checks, queue-set full note, overwrite note, recursive count/give path, priority re-inherit check. | Duplicate checks removed; full-set drop documented in `docs/differences.md`; overwrite rule test verified; recursive give path confirmed by queue tests; inherit path matches reference repeated call. |
| Low | `stream_buffer.blood` | `begin_read` comment for zero-length message; ISR cap explanation. | Comment corrected; stream cap comment added. |
| Low | `port/esp32s3.blood` | Busy spin comment; lock re-entry; halt terminal behavior. | Comment notes bounded spin on two cores and forbidden re-entry; `halt()` is the target terminal stop. |
| Low | `queue_tests.blood` | Mutex test comment described a round-robin workaround. | Comment now says suspending `med` lets `low` run. |
| Low | `scheduler_tests.blood` | `hi` name, no-op bindings, timeout state clarity. | Renamed to `idle`, removed no-op bindings, second timeout check uses refreshed state with comment. |
| Low | `event_groups_tests.blood` | Test name claimed a trap check. | Renamed to `event group uses all 24 event bits`; comment notes invalid masks trap. |
| Low | `task_utils_tests.blood` | Handle-0 comment was inaccurate. | Comment now matches `task_get_number(0)` explicit absent-handle behavior. |
| Low | `docs/differences.md` | `Queue.id()` notation and queue-set full behavior. | Notation unified to `Queue.id`; queue-set full drop documented. |
| Low | `timers.blood` | `alloc_pending_slot` lock serialization not visible. | Comment states caller holds kernel/port lock; port serializes both task and ISR paths. |
| Low | `timers_tests.blood` | Comment conflict about blocked timer command. | Reworded to say task waits on queue and command is not enqueued until space exists. |
| Low | `scheduler.blood` | `idle_task_handle` hardcoded `core >= 2`. | Removed literal; config assertion bounds cores to 1..2. |

## Final finish gate

Run from `/Users/jtally/blood/PureBloodedRTOS` with
`BLOOD_STD_STORE=/tmp/stdstore-pureblooded`:

- `blood check .` -> `ok: check`
- `blood lint .` -> `ok: 0 lint findings`
- `blood test .` -> `ok listed=0 picked=91 executed=13 passed=91 failed=0 skipped=0 refused=0 cached=78`
