# Architecture review 13 — 64-byte DCache-line heap alignment

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh read-only session).
Scope: `runtime/heap.blood` 1-115, `runtime/runtime_tests.blood` 295-390.

## Verdict: APPROVE WITH NOTES (no blocker/high/medium findings)

`HEAP_HEADER_BYTES`/`HEAP_ALIGN` raised 16 -> 64 and `HEAP_MIN_BLOCK_BYTES`
32 -> 128 so every heap payload is 64-byte aligned to the ESP32-S3 DCache line;
`heap_align_valid` accepts 1..=64. Tests update expected block sizes, alignment,
minimum region, and cycle bound. Reviewer verified overflow/cycle guards and
exact-fit/coalescing arithmetic.

Info note: `total < HEAP_MIN_BLOCK_BYTES` is unreachable because a positive
allocation already yields `need >= 64` and `total >= 128`; kept as a defensive
guard.

## Finish gate

Run from `/Users/jtally/blood/PureBloodedPlatform/runtime`:

- `blood check .` -> `ok: check`
- `blood lint .` -> `ok: 0 lint findings`
- `blood test .` -> `ok listed=0 picked=13 executed=9 passed=13 failed=0 skipped=0 refused=0 cached=4`
