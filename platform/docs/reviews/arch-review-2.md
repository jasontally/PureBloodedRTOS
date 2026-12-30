# Architecture review 2: continuous command+DMA SPI/display path

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: S3
write_command_dma collapses command/DMA errors to Timeout like sibling
write_command/read_command (consistent); nodc test checks command and
descriptor words but not CS-held ordering (hardware verified on C6).

Changes:
- `drivers/spi.blood`: add `Spi.write_command_dma(host, cs, cmd, data_addr,
  bytes, desc_addr, quad)` and S3 Spi.Esp32 implementation (CS low, single-line
  command, GDMA data, CS high).
- `drivers/lcd.blood`: LcdPanel.Esp32.tx_color_dma uses write_command_dma when
  `dc` is `.None`, keeping hardware CS low across QSPI color command and DMA
  pixels instead of splitting into two CS transactions (root cause of black
  C6 AMOLED demo output).
- `drivers/drivers_tests.blood`: no-D/C tx_color_dma assertions.
- `drivers/docs/interface.md`: document new operation and no-D/C DMA path.

Evidence:
- `blood-dev-new test --frozen`: 61/61 passed; check ok; lint 0 findings.
