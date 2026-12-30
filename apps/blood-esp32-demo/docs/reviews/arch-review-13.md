# Architecture review 13 — bump esp32s3 pin for super watchdog fix

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh review subagent).

## Verdict: APPROVE (no findings)

Mechanical pin bump `esp32s3` from `359ebf2` to
`626e623f5ca9a8c1fe8a1b59f89e546a9aaeb47c` to pick up the super watchdog (SWD)
disable fix; `package.lock` regenerated (`pkg: 12 verified dependencies`).

Files read:
- `blood/package.blood` lines 12-16
- `blood/package.lock` lines 49-56

Validation: `blood check` ok; `blood lint` 0 findings; 16/16 tests pass;
`blood build --target esp32s3 --opt=s` ok, image 320592 bytes.
