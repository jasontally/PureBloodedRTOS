[![PureBloodedESP32C6 — ESP32-C6 live integration](assets/og.svg)](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32c6)

# PureBloodedESP32C6

ESP32-C6 live integration layers for the pure-Blood platform. Requires the
`jasontally/blood` fork branch `riscv-port` (v0.0.26 base, `riscv32imac` /
`riscv32imafc` targets); `package.blood` keeps the Blood `0.0.26` toolchain
compatibility pin.

Current status:
- `mmio.blood`: `Mmio.Live` over `std.hw.mmio_read32`/`write32`/`fence`.
- `console.blood`: USB-Serial-JTAG console (nonblocking bounded write) and
  UART0 output, plus pure decimal formatting and host tests.
- `linker/esp32c6.ld`: ESP32-C6 flash/SRAM layout for the stock IDF bootloader
  at app offset `0x10000` (`0x42000020` appdesc segment, code at next 64 KiB page
  `0x42010020`), verified on hardware with `riscv32imac`.
- `gpio.blood` + `i2c.blood`: C6 GPIO pad/matrix helpers and `drivers.I2c`
  implementation (`I2c.C6`) for I2C0. Hardware-verified 400 kHz scan on
  SDA=GPIO8/SCL=GPIO7: ACK at `0x15` (CST820 touch), `0x18` (ES8311),
  `0x20` (TCA9554), `0x34` (AXP2101), `0x51` (PCF85063), `0x6B` (QMI8658),
  identifying the V2 CO5300/CST820 board (368x448 AMOLED, no PSRAM).
- `time.blood`: `Time.C6` over C6 SYSTIMER unit 0 (16 MHz ticks).
- `spi.blood`: `Spi.C6` polled GPSPI2 (SPI2) master for QSPI panel traffic.
  A configured `cs` pin is routed to hardware SPI2_CS0 (not GPIO-driven), with
  register values matched to the ESP-IDF C6 reference; `write_command` and
  `read_command` keep CS low across both phases. The
  `write_dma`/`write_dma_begin` methods return `InvalidConfig` until a C6 GDMA
  transport is added.
- `co5300.blood`: CO5300 368x448 AMOLED vendor init and windowed RGB565 drawing
  (16-column V2 offset). Hardware-verified on the C6 board: full-screen red/green
  and the device verification UI render through `bsp.Display.draw_rows`.
  The panel does not accept a single-row window; callers draw at least two rows
  per call (`co5300_draw_rows` rejects height 1 with `InvalidWindow`).
- `touch.blood`: CST820/CST816-compatible touch report decode/init/read over I2C0.
  Hardware: chip ID `0xB7`, init ok, idle report `points=0 x=0 y=0`.
- `power.blood`: AXP2101 PMIC status and ADC voltage/battery readings over I2C0.
  Hardware: chip ID `0x4A`, `adc_ctrl=0x1D`, vbus presence, system `3733 mV`,
  vbus `5248 mV` with no battery attached.
- `i2s.blood`: `I2s.C6` standard-mode I2S0 TX/RX over GDMA channel 0, with
  PCR XTAL clocks, full-duplex BCK/WS signal loopback, circular TX ring, and
  a 16 KiB internal-SRAM audio DMA window at `0x4085_A000` reserved by the
  linker (TX first half, RX second half). Hardware-verified audio probe:
  `board init ok`, `tx_chunks=8 tx_ok=1`, `vol_ok=1 amp_ok=1`, two full
  2046-sample microphone captures (`cap1=1 cap2=1`, 1015 samples differed;
  silent room peak 141, RX_EOF_NUM=4091); default DAC volume 0 and PA off.
- `security.blood`: disables the reset-default HP/LP APM control filters that
  otherwise block non-TEE bus masters such as GDMA (`0x6009_90C4`,
  `0x6009_98C4`, `0x600B_38C4`, called by the DMA enable path), and provides
  `c6_disable_rwdt()` to stop the LP/RTC watchdog left in flashboot mode by the
  stock IDF bootloader (called by the C6 board `Board.init`).

## Stack layers

See [Stack layers](../../README.md#stack-layers) in the root README for the diagram, layer map, and dependency table.
