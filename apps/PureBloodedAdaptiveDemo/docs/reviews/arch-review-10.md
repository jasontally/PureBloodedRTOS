# Architecture review 10 — shared adaptive demo core and C6 entry

Reviewers: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Round 1 reviewed the interim `adaptivedemoshared` package: APPROVE WITH NOTES (low: zero-dimension fit guard, long-press radius literal, duplicated catch arms). Round 1 S3 review requested moving the shared code out of `apps/`.

Final round after moving the shared logic into `blooddemocore/adaptive.blood`:

Files read: blooddemocore/adaptive.blood 1-246, main.blood 1-134, package.blood.

## Verdict: APPROVE WITH NOTES

- LOW adaptive.blood:130-174 — self-qualified `blooddemocore.` inside namespace. Harmless; check gate passes.
- LOW main.blood:117-119 — failed row DMA stops demo_task after `draw failed`. Accepted for hardware-validated run.
- INFO main.blood uses blooddemocore symbols defined in demo.blood; resolved by `blood check`.

Fixed from round 1: zero-dimension fit guard, `UI_LONG_PRESS_SQ = 144`, shared code moved into blooddemocore. No open blocker/high/medium findings.

Hardware: C6 adaptivedemo built, one banner, `fit=368 off=0,40 detail=2`, frames with unchanged hashes (frame 80 hash 58513), no panic/WDT. Gate: check ok, 480 tests passed, lint 0.
