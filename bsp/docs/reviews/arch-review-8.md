# Architecture review 8: C6 board hardware CS, reset timing, RWDT and pins

Fresh Haiku 5.5 reviewer (`opencode-go/claude-haiku-5-5#low`) read:
- `boards/waveshare_esp32c6_touch_amoled_1_8/lib.blood` 1-165
- `boards/waveshare_esp32c6_touch_amoled_1_8/audio.blood` 1-88
- `boards/waveshare_esp32c6_touch_amoled_1_8/board.blood` 1-14
- `boards/waveshare_esp32c6_touch_amoled_1_8/AGENTS.md` 1
- `boards/waveshare_esp32c6_touch_amoled_1_8/package.blood` 1-14

Prior review 7 asked for the stale `esp32c6` pin to be bumped so
`c6_disable_rwdt` resolves. Resolved: all BSP packages now pin
PureBloodedPlatform `36d52e5`; C6 board pins esp32c6 `11468f3`; package.lock
regenerated (5 verified dependencies).

Verdict: APPROVE WITH NOTES (no blocker/high/medium findings).
- Low `lib.blood` 108: `pin - 1` underflows only for pin 0; all callers pass
  compile-time constants 5, 6, 8. Accepted with documented 1..8 contract.
- Low `lib.blood` 143-164: power helpers map I2C/device errors to `.Device`;
  consistent within the file. Accepted.
- Note `audio.blood` 36-42: sample-length cap is enforced by the I2S buffer
  helpers; verified in platform driver contract.

Checks with fork `blood-dev`: BSP workspace test 15/15 passed, check ok, lint 0.
