# Architecture review 1 — generic PureBloodedBSP

- Reviewer: `opencode-go/claude-haiku-5-5#low` (subagent session `ses_d4f3f5eedffe1KzDzB51tvRc4o`)
- Scope: initial implementation of `bsp`, `components/{tca9554,cst816,st77916,es8311}`, and `boards/waveshare_esp32s3_touch_lcd_1_85c`
- Gate at review: `blood check` ok; `blood lint` 0 findings; `blood test` 13 passed, 0 failed
- Initial verdict: **CHANGES NEEDED**
- Re-review verdict: **APPROVE** (reviewer session `ses_d4f3f5eedffe1KzDzB51tvRc4o`); no blocker or high finding remains. Review record updated and commit/push follows.

## Findings and resolution

| # | Severity | Finding | Resolution |
|---|---|---|---|
| 1 | High | Claimed `Touch.poll(mut tracker)` loses state because `TouchTracker` is `Copy`. | Rebutted: Blood `mut` parameter is a mutable borrow, not a by-value copy (`language.md:117`). The board touch test polls the same tracker through Down, Move, Up, and a queued collapsed-tap Down+Up pair and passes. Docs now state the mutable borrow retains state across calls. Re-review confirmed the finding is invalid. |
| 2 | High | `Display.wait_idle` contract mismatch between component `bool` and BSP `BoardError`. | Fixed docs: `st77916` document that `wait_idle` returns `bool` (component contract), `bsp` documents that `Display.wait_idle` maps false to `BoardError.Timeout`. |
| 3 | Medium | `Touch.poll` read CST816 over I2C on every poll. | Fixed: `Touch.poll` reads only after a GPIO interrupt edge or while `tracker.was_down`; idle polls return `.None` without I2C traffic. Docs updated and test still passes. |
| 4 | Medium | `st77916.draw_rows` bounds / `buf[j]` indexing concern. | `draw_rows` already validates exact pixel length before any index and fails `InvalidPixels`. Added explicit init-table length/offset bounds guard before `buf[j]` writes (also covered by `st77916` table test). |
| 5 | Medium | Thin component/board test coverage. | Board tests exercise all layers with fake drivers and poll one tracker across multiple calls; `cst816_tests` covers pressed/lift-only/release/invalid-coordinate reports; `st77916_tests` validates all 184 header entries stay within the 16-byte buffer and 211-byte data table. |
| 6 | Low | `scan_devices` treats I2C errors as device absent. | Documented in `boards/waveshare_esp32s3_touch_lcd_1_85c/docs/interface.md`. |
| 7 | Low | `runtime.Time` in `Touch` needs appears unused. | Required transitively by `tca9554.reset_output` (delay after reset); the compiler rejects removing it. Documented in board interface. |
| 8 | Low | `package.lock` untracked. | Committed with the package changes; pin synced to PureBloodedPlatform `eeb6c13fabaff6f10202841ad09648389bcb0f94` for World Flip integration. The additive `I2s.write_tx`/`wait_tx` methods are implemented in the board fake I2s layer. |
| 9 | Low | No review record. | This file. |

No blocker or open high finding remains; fixes are checked with `blood check`,
`blood lint`, and `blood test` before commit.
