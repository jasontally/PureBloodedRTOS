# Architecture review 10: C6 board display DMA delegation

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Notes: reviewer read
only BSP files, not C6 source; parameter types/variants were verified by C6
review/tests and BSP build. Package lock verified with `blood pkg lock`.

Changes:
- C6 board `Display.draw_rows_dma` delegates to
  `esp32c6.co5300_draw_rows_dma(panel_config(), y0, y1, data_addr, bytes,
  desc_addr)`, mapping Co5300Error Lcd -> BoardError.Lcd and window/pixel
  errors -> InvalidConfig. `draw_rows_dma_start` remains Unsupported.
- Board package pin bumped to PureBloodedESP32C6 7a79f2085cb4a8be2000ff25e645b2a158af659a.
- `package.lock` refreshed (5 verified deps).

Evidence:
- `blood-dev-new test --frozen`: 15/15 passed; check ok; lint 0 findings.
