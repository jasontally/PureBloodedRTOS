# Architecture review 4 — sync platform pin to a8b7c82

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh review subagent).

## Verdict: APPROVE (no findings)

Mechanical dependency-pin sync from PureBloodedPlatform `7365906` to
`a8b7c82f7a905f9ce96f47eec3276005c299a21d` (I2S PCM companding bypass fix).
Only rev strings in drivers/runtime/soc deps and the matching package.lock
entries changed; runtime/soc content and hashes are unchanged.

Files and line ranges read:
- `package.lock` 4-30
- `bsp/package.blood` 1-10
- `components/cst816/package.blood` 1-9
- `components/es8311/package.blood` 1-10
- `components/st77916/package.blood` 1-10
- `components/tca9554/package.blood` 1-10
- `boards/waveshare_esp32s3_touch_lcd_1_85c/package.blood` 1-18
- skill file 1-120

Validation: `blood pkg lock` -> `pkg: 3 verified dependencies`. `blood check`
hits a pre-existing unrelated FakeI2s method gap in `board_tests.blood` that
also exists at the old pin.
