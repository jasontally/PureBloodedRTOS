# Architecture review 11: C6 SPI2 GDMA display transport

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: spi.blood
header still said GDMA refused (fixed); validation test could cover
descriptor-address bounds (added assertions). Hardware DMA verification was
still pending at review time.

Changes:
- New `gdma.blood`: shared C6 GDMA channel-pair constants/helpers extracted
  from i2s.blood (pair 0 I2S audio, pair 1 SPI2 display), descriptor word
  builder/test, GPADMA enable/clk/APM helper, display DMA window constants.
- `i2s.blood` uses the extracted helpers.
- `spi.blood`: synchronous TX DMA in `Spi.C6.write_dma` using GDMA pair 1:
  internal-SRAM validation, 12-byte descriptor chain, SPI2 DMA_CONF TX enable,
  USER/USER1/CTRL/MS_DLEN programming, GDMA link start, poll TRANS_DONE and
  cleanup/abort; pure validation test. Async `write_dma_begin` remains
  `InvalidConfig` until C6 interrupt routing exists.
- `co5300.blood`: factored window setup and added `co5300_tx_color_dma` /
  `co5300_draw_rows_dma` over `drivers.LcdPanel.tx_color_dma`.
- `linker/esp32c6.ld`: reserves 16 KiB display DMA window at 0x4085_6000 below
  the audio DMA window (heap_end 0x40856000).

Evidence:
- `blood-dev-new test --frozen`: 15/15 passed; check ok; lint 0 findings.
- Hardware DMA verification recorded in the AdaptiveDemo runner commit.
