# Architecture review 9: CST820 lift-only suppression and C6 pin bump

Fresh Haiku 5.5 reviewer (`opencode-go/claude-haiku-5-5#low`) read:
- `boards/waveshare_esp32c6_touch_amoled_1_8/touch.blood` 1-45 (full file)

Verdict: APPROVE WITH NOTES (no blocker/high/medium).
- CST820 board Touch layer passes `lift_only: false` to `TouchTracker` and
  `read_sample` returns `.Some` only for pressed samples. Release reports
  still feed the tracker to produce Up while `pressed` stays true for taps.
- Low `touch.blood` 29: release-handling correctness depends on
  `bsp.TouchTracker`; verified in platform contract/tests and by raw CST820
  hardware logs.
- Pins bumped: `esp32c6` e7c27a9 -> ca43169 (includes touch release fix and
  I2S full-duplex clock fix); package.lock regenerated.

Checks with fork `blood-dev`: BSP test 15/15 passed, check ok, lint 0.
