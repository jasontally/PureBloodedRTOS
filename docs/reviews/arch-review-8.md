# Architecture review 8 — spinlock contention and tick dispatch metrics

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh read-only sessions).
Scope: `port/esp32s3.blood` 15-55, 135-210, 475-565.

## Verdict: APPROVE WITH NOTES (no blocker/high/medium findings)

Added `PerfMetrics` with wrapping `lock_contentions`/`lock_spin_iters` counters
(updated under lock after a contended acquisition) and
`tick_lock_cycles_last`/`max` measured from tick ISR entry before `port_lock`
through kernel update, using `wrapping_sub`. `perf_metrics`/`reset_perf_metrics`
snapshot/reset under `locked`. Reviewer verified wrap safety, lock coverage,
and tick span semantics.

Notes accepted: PerfMetrics doc wording sits on `perf_metrics`; existing bare
RtosState fields follow file pattern; `cycle_count` u32 type confirmed by check.

## Finish gate

From `PureBloodedRTOS`:

- `blood check .` -> `ok: check`
- `blood lint .` -> `ok: 0 lint findings`
- `blood test .` -> `ok listed=0 picked=91 executed=12 passed=91 failed=0 skipped=0 refused=0 cached=79`
