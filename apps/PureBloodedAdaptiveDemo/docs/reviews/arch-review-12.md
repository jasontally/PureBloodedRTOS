# Architecture review 12 — C6 adaptive perf entry (shared with demo review 21)

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`), chunk covering apps/PureBloodedAdaptiveDemo/main.blood and apps/blood-esp32-demo/blood/platform.blood (diff lines 1-149); full record in `apps/blood-esp32-demo/docs/reviews/arch-review-21.md`.

## Verdict: APPROVE WITH NOTES

- Verified `P_APP_LAST_US = APP_BASE + 21` is in range; C6 ns-to-Q8 conversion (16,666,667 ns per tick) matches S3's 15360 Q8/s with the same 64..2048 clamp; `P_APP_LAST_US` is initialized in app_init before app_step reads it.
- LOW: `fit.dst_y + 70` magic title-band offset -> replaced with `blooddemocore.TITLE_BAND_ROWS` (const in core).
- LOW: `mut_dt` immutable local misnamed -> renamed `dt_ns`.
- LOW: `src_cols` still allocated on the native path -> accepted (tiny; keeps the scaled fallback simple).
- No blocker/high/medium findings.

C6 hardware after this change: `fit=360 off=4,44 native=1`; ambient frame ~70-78 ms (previously ~113-117 ms); game runs on real elapsed time (`T` injection: long-press enters Ichor Skimmer, taps jump, score and obstacles advance); README demo GIF re-recorded with this firmware.
