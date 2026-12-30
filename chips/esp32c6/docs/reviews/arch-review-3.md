# Architecture review 3: C6 SPI/time/GPIO layer and CO5300 display

Reviewers: two fresh Haiku 5.5 sessions (opencode-go/claude-haiku-5-5#low):
- `spi.blood`, `time.blood`, `package.blood`: APPROVE WITH NOTES
- `gpio.blood` (Gpio.C6), `co5300.blood`, README: APPROVE WITH NOTES

Findings resolved:
- Medium `spi.blood`: added test enforcing `drivers.SPI_POLL_BYTES <= 64` (16-word FIFO).
- Low `spi.blood`: `spi_begin_config` and `spi_exec` now fail `.Timeout` if
  `CMD_UPDATE` never clears.
- Low `time.blood`: documented snapshot-valid fallback in `c6_systimer_now_ticks`;
  removed dead `ready` guards in `Time.C6`.
- Low `gpio.blood:177`: parenthesized the interrupt-enable shift expression.
- Low `co5300.blood`: documented the V2 16..383 column window.
- Accepted notes: GPIO interrupt functions have no mock test (hardware not yet
  exercised); CO5300 window/CASET packing test not added; LcdPanel errors map
  to `Error.Lcd` (cause dropped); GDMA SPI methods intentionally refused until
  a C6 DMA transport exists.

Hardware verification (Waveshare ESP32-C6-Touch-AMOLED-1.8 V2, CO5300/CST820):
- `blood-dev test`: 7/7 passed, check ok, lint 0.
- Native Blood `riscv32imac` display test flashed at 0x10000:
  TCA9554 reset over I2C0, SPI2 QSPI at 40 MHz on GPIO0..5, CO5300 init and a
  full-screen seven-bar RGB565 pattern; USB-Serial-JTAG log:
  `tca reset done` / `spi configured` / `co5300 init ok` / `pattern drawn` /
  `DISPLAY_TEST_DONE`.
