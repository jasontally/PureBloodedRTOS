# Architecture review 5: Waveshare ESP32-C6-AMOLED-1.8 board package

Reviewer: fresh Haiku 5.5 session (opencode-go/claude-haiku-5-5#low).

Files read: new board package (`package.blood`, `lib.blood`, `display.blood`,
`touch.blood`, `board.blood`, `AGENTS.md`), `package.lock` diff, and
`boards/waveshare_esp32s3_touch_lcd_1_85c/board_tests.blood` FakeI2s stubs.
Verdict: APPROVE WITH NOTES.

Findings resolved:
- Medium `board.blood`: documented that audio (ES8311/I2S) is not wired yet on
  this C6 revision; Board.init covers display, touch, backlight brightness, and
  AXP2101 power.
- Low `touch.blood`: `read_sample` now returns `None` unless pressed or
  lift-only report is present.
- Low `display.blood`: commented that AMOLED brightness is a 0..255 panel
  command rather than LEDC PWM.
- Low `board.blood`: call `Backlight.init()` and use
  `bsp.BACKLIGHT_DEFAULT_PERCENT`.
- Fixed pre-existing workspace check drift by adding the three missing
  `drivers.I2s` ring-EOF stub methods to the S3 board tests FakeI2s.

Hardware verification (native Blood riscv32imac UI probe on ESP32-C6 V2):
- `board init ok 368x448`, `scan_mask=63` (all six I2C devices), `vbus=1`,
  `sys_mv=3732`, full seven-bar pattern drawn through `bsp.Display.draw_rows`,
  `BOARD_UI_DONE`.
- Workspace `blood-dev check` ok, `test` 15/15, `lint` 0.
