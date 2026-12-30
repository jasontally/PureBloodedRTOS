# Architecture review 1: LCD command framing and CS ownership

Fresh Haiku 5.5 reviewers (`opencode-go/claude-haiku-5-5#low`) reviewed:
- `drivers/lcd.blood` 1-263, `drivers/drivers_tests.blood` 590-670,
  `drivers/docs/interface.md` 140-190.

First pass: CHANGES REQUESTED.
- High `lcd.blood`: dc-Some command errors left CS asserted. Fixed: error
  paths release CS before failing in `tx_param`, `tx_color`, `rx_param`.
- Medium `lcd.blood`/`interface.md`: DMA CS ownership was ambiguous. Fixed by
  documenting the handoff: `tx_color_dma` owns GPIO CS throughout;
  `tx_color_dma_start` holds GPIO CS low for the command phase then passes
  `cfg.cs` to `Spi.write_dma_begin`, whose transfer state raises CS on final
  completion.

Second pass: APPROVE WITH NOTES.
- Low `drivers_tests.blood` 650-654: no test for the `tx_color_dma_start`
  start-failure CS release path. Code reviewed correct; accepted as a test gap
  until a fake SPI DMA failure layer is added.
- Accepted notes: CS release on DMA start failure is a harmless idempotent
  GPIO write; dc-None command framing goes through `Spi.write_command` /
  `read_command` with `cfg.cs`.

Checks with fork `blood-dev`: drivers tests 15/15 passed, check ok, lint 0.
