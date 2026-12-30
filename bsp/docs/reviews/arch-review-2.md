# Architecture review 2 — ST77916 QSPI command encoding and init

Reviewer: `opencode-go/claude-haiku-5-5#low` (independent review subagents).
Rounds:
1. `components/st77916/lib.blood` lines 1-199, `components/st77916/st77916_tests.blood` lines 1-17, `components/st77916/docs/interface.md` lines 1-38; `boards/waveshare_esp32s3_touch_lcd_1_85c/board_tests.blood` lines 860-975.
2. `components/st77916/lib.blood` lines 1-196, `components/st77916/st77916_tests.blood` lines 1-109, `components/st77916/docs/interface.md` lines 1-38; `boards/waveshare_esp32s3_touch_lcd_1_85c/board_tests.blood` lines 860-975.

## Verdict: APPROVE WITH NOTES (no blocker/high/medium findings)

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| High | `components/st77916/lib.blood` | QSPI command words placed the command in bits 7:0 instead of bits 15:8, so the panel ignored commands. | Fixed `tx_param` (`0x02 << 24 | cmd << 8`), `tx_color`/`tx_color_dma` (`0x32 << 24 | 0x2C << 8`), and `read_reg` (`0x0B << 24 | reg << 8`). Board tests updated to `0x02000100`, `0x02003600`, `0x02003A00`, `0x02002A00`, `0x02002B00`, `0x02002900`, `0x32002C00`. |
| High | `components/st77916/lib.blood` | Panel needed software reset before MADCTL/COLMOD/table. | `init` sends SWRESET (`0x01`) then waits 120 ms before MADCTL/COLMOD and the 184-entry vendor table. |
| Low | `components/st77916/lib.blood` | Explicit trailing DISPON duplicated the table's last entry (`0x29`). | Removed explicit DISPON constant/send and updated docs and board test count (187 params, last index 186 is `0x02002900`). |
| Low | `components/st77916/st77916_tests.blood` | No runnable test for the fixed command-word encoding. | Added fake `drivers.LcdPanel` layer and test asserting words for `tx_param` (SWRESET, MADCTL), `tx_color`, and `read_reg`. Added `@derive(Copy)` to the test record struct after lint advice. |
| Low | `components/st77916/docs/interface.md:37` | Doc claimed host tests also fake `runtime.Time`. | Changed to state only `drivers.LcdPanel` is faked. |

The revert to the 181-entry default table was tested and is not used; the 184-entry vendor V2 table (`vendor_specific_init_new`) is the working table.

## Hardware verification

Waveshare ESP32-S3-Touch-LCD-1.85C: pure-Blood XIP firmware with this BSP, Platform SPI `CLK_MODE=0`, and asset pack at flash `0x200000` renders the title screen correctly.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedBSP`:

- `~/.blood/bin/blood test components/st77916/st77916_tests.blood boards/waveshare_esp32s3_touch_lcd_1_85c/board_tests.blood` -> `ok listed=0 picked=9 executed=7 passed=9 failed=0 skipped=0 refused=0 cached=2`
- `~/.blood/bin/blood check components/st77916/ boards/waveshare_esp32s3_touch_lcd_1_85c/` -> `ok: check`
- `~/.blood/bin/blood lint components/st77916/ boards/waveshare_esp32s3_touch_lcd_1_85c/` -> clean

## Pin sync review

Reviewer `opencode-go/claude-haiku-5-5#low` approved syncing every
PureBloodedPlatform dependency in the five package manifests and
`package.lock` from `eeb6c13` to `b2726be` (drivers hash changed, runtime/soc
hashes unchanged). `blood pkg lock` reported `pkg: 3 verified dependencies`.
