# Architecture review 7 — safe is_started before root init

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh read-only session).
Scope: `port/esp32s3.blood` 140-160, target `std/port.blood` 94-125.

## Verdict: APPROVE (no findings)

`is_started()` now checks `std.port.find_root<RtosState>()` first and returns
false when no root exists, avoiding a trap when early boot console code calls it
before `init()`. Reviewer confirmed `find_root` returns Some only for an
initialized matching type, so `locked`/`with_root` is safe on that branch.

## Finish gate

From `PureBloodedRTOS`:

- `blood check .` -> `ok: check`
- `blood lint .` -> `ok: 0 lint findings`
- `blood test .` -> `ok listed=0 picked=91 executed=12 passed=91 failed=0 skipped=0 refused=0 cached=79`
