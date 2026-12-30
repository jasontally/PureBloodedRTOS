# drivers interface

Status: interface_ready (package `drivers`, namespace `drivers`). Pure Blood,
`caps: []`, no FFI, no board/game/RTOS kernel/bootloader code, no ESP-IDF or
FreeRTOS dependency. The package contains generic Blood services and
host-testable ESP32-S3 register implementations over `soc.Mmio`. Live hardware
wiring (the `soc.Mmio` layer and the target primitives from
[jasontally/blood](https://github.com/jasontally/blood) branch
`pureblooded-target`) is supplied by the `PureBloodedESP32S3` package and by
tests.

Every ESP32-S3 implementation is a layer named `Service.Esp32` and needs only
`soc.Mmio` (or the generic service, for `LcdPanel.Esp32`). Host tests provide
an in-memory `soc.Mmio` layer, so the register model is exercised without
hardware.

## Services and types

### `gpio.blood` — `Gpio`

- `PinMode` (`Disabled`, `Input`, `Output`, `InputOutput`, `OpenDrain`),
  `Pull` (`None`, `Up`, `Down`), `Drive` (`Weak`, `Medium`, `Strong`, `Max`),
  `GpioConfig { mode, pull, drive, filter, initial_high }`.
- `GpioError { InvalidPin { pin } }`.
- `service Gpio`:
  `configure(pin, cfg)`, `write(pin, high)`, `read(pin)`,
  `set_pull(pin, pull)`, `set_open_drain(pin, on)`,
  `set_input_enable(pin, on)`, `set_output_enable(pin, on)`,
  `set_interrupt(pin, kind: soc.GpioIntr)`, `enable_interrupt(pin, on)`,
  `interrupt_pending(pin)`, `clear_interrupt(pin)`. All fallible operations
  fail `GpioError`.
- Helpers: `try_write(pin, high)`, `read_or_low(pin)`.
- `layer Gpio.Esp32: Gpio needs { soc.Mmio }` programs IO_MUX pads, GPIO
  matrix output routing, pull/drive/filter, open-drain, and interrupt status
  through `soc.gpio`.

### `i2c.blood` — `I2c`

- Constants `I2C_PORT_0` (I2C_EXT0), `I2C_PORT_1` (I2C_EXT1),
  `I2C_MAX_WRITE` (30), `I2C_MAX_READ` (31).
- `I2cConfig { sda, scl, freq_hz = 100_000, source_hz = 40_000_000 }`,
  `I2cError { InvalidPort, InvalidPin, InvalidAddress, InvalidConfig, Nack,
  Timeout, TooLong }`.
- `service I2c`:
  - `configure(port, cfg)` — enables clock, pulses reset, routes open-drain
    SDA/SCL with pull-ups (`OEN_SEL=1` so `GPIO_ENABLE_REG` controls pad
    output enable, plus `CTR_CLK_EN` bit 8 as hardware-verified on the
    Waveshare ESP32-S3-Touch-LCD-1.85C), programs timing.
  - `probe(port, addr) -> bool` — address ACK check: false on NACK, fails
    `Timeout` on a bus stall (other validation errors also propagate).
  - `write(port, addr, data)` — START, address+W, data, STOP.
  - `read(port, addr, mut out)` — START, address+R, data, STOP.
  - `write_read(port, addr, write, mut out)` — repeated-START exchange.
  - Bus stalls fail `Timeout`; missing ACKs fail `Nack`.
- Helpers needing `I2c`: `write_reg(port, addr, reg, val)`,
  `read_reg(port, addr, reg) -> u8`, `read_regs(port, addr, reg, mut out)`.
- Pure register model: `i2c_base(port)`, `i2c_cmd_word(...)`,
  `i2c_timing(source_hz, freq_hz) -> Option<I2cTiming>`,
  `layer I2c.Esp32: I2c needs { soc.Mmio }`.
- Limit: one hardware command chunk; writes are limited to `I2C_MAX_WRITE`
  bytes, reads/combined exchanges to `I2C_MAX_READ`. Larger transfers fail
  `TooLong`. This covers board register devices (TCA9554, CST816, ES8311).

### `spi.blood` — `Spi`

- Constants `SPI2_HOST` (0), `SPI3_HOST` (1), `SPI_POLL_BYTES` (64),
  `SPI_DMA_CHUNK_BYTES` (32736), `SPI_DMA_DESC_BYTES` (96),
  `GDMA_DESC_MAX_BYTES` (4092), `GDMA_DESC_BYTES` (12).
- `SpiMode` (`Mode0`..`Mode3`),
  `SpiConfig { sclk, mosi, miso, data2, data3, cs, freq_hz, source_hz, mode }`,
  `SpiError { InvalidHost, InvalidPin, InvalidConfig, Timeout }`.
- `SpiDmaTransfer { host, cs, data_addr, bytes, desc_addr, quad, offset,
  chunk_bytes, active, failed }` — state for a continuous chunked DMA write;
  `spi_dma_idle()` returns an inactive state for root initialization.
- `service Spi`:
  - `configure(host, cfg)` — enables SPI2/SPI3 and their DMA clocks, routes
    FSPI/SPI3 GPIO matrix signals (including quad IO1/IO2/IO3 and optional CS
    output), programs clock, and selects clock mode 0 (SCLK stops while CS is
    inactive; mode 3 prevents the ST77916 QSPI panel from accepting commands).
  - `write(host, cs, data, quad)` — single-line or quad data write (polled).
  - `write_dma(host, cs, data_addr, bytes, desc_addr, quad)` — single-line or
    quad write through a GDMA TX channel. `bytes` must be non-zero;
    `data_addr` is in DMA-capable internal RAM (4-byte aligned, within
    `soc.DMA_LOW..DMA_HIGH`) or PSRAM (16-byte aligned); `desc_addr` points to
    `SPI_DMA_DESC_BYTES` (96) bytes inside `soc.DMA_LOW..DMA_HIGH`, 4-byte
    aligned (for example the app's internal DMA window), reused as the link
    list. Invalid buffer arguments fail `InvalidConfig`. The driver builds
    4092-byte descriptors, writes back dirty PSRAM cache blocks using the
    configured DCache block size, and splits transfers over 32736-byte SPI
    user phases internally. On timeout it stops/resets the GDMA channel, ends
    or resets the SPI user phase, and clears DMA mode before releasing CS.
  - `write_dma_begin(host, cs, data_addr, bytes, desc_addr, quad) -> SpiDmaTransfer`
    — validates, writes back the full PSRAM range once if needed, drives CS
    low, programs and starts the first chunk (up to 32736 bytes), enables
    `SPI_DMA_INT_ENA.TRANS_DONE`, starts `CMD_USR`, and returns immediately
    with `active = true`. The driver installs no interrupt; the caller routes
    the SPI2/SPI3 peripheral source (21/22 on ESP32-S3; S3 has no separate SPI
    DMA source) to a free CPU interrupt and calls
    `spi_dma_irq_step` from that handler. Each interrupt clears TRANS_DONE,
    starts the next 32736-byte chunk while keeping CS low, and after the last
    chunk writes `DMA_CONF = 0`, clears `TRANS_DONE` interrupt enable, raises
    CS, and sets `active = false` (or `failed = true` if a chunk cannot
    start; the failure path may poll up to ~20,000 register reads in the
    handler while aborting the channel). `offset`/`chunk_bytes` describe the
    in-flight chunk.
  - `read(host, cs, mut out, dummy_bits, quad)` — read after dummy clocks.
  - `write_command(host, cs, cmd, data, quad)` — command bytes on one line,
    then data (quad when set), CS held low across both phases.
  - `write_command_dma(host, cs, cmd, data_addr, bytes, desc_addr, quad)` —
    command bytes on one line, then `bytes` at `data_addr` through GDMA in one
    continuous CS-held transaction.
  - `read_command(host, cs, cmd, dummy_bits, mut out, quad)`.
- Pure helpers: `spi_base(host)`, `spi_clock_reg(source_hz, freq_hz)`,
  `spi_dma_idle()`, `spi_dma_begin(...) -> Result<SpiDmaTransfer, SpiError>`,
  `spi_dma_irq_step(mut t: SpiDmaTransfer) -> SpiDmaTransfer`,
  `spi_dma_abort_transfer(mut t: SpiDmaTransfer) -> SpiDmaTransfer` (timeout
  cleanup: abort channel, clear status/enable, raise CS, inactive + failed),
  and `spi_dma_clear_status(host)` (inactive-ISR guard: clear SPI DMA status
  and TRANS_DONE enable). The step helper is safe to call from an interrupt
  handler with `soc.Mmio` provided; it is a no-op without `TRANS_DONE` or when
  inactive.
- `layer Spi.Esp32: Spi needs { soc.Mmio }`.
- Limits: polled transfers use the CPU-controlled W0..W15 buffer in 64-byte
  chunks with no DMA/interrupts. Bench data on the Waveshare 360x360 panel:
  ~2.1 s/half (~0.22 fps) at 20 MHz CPU and an estimated ~124 ms/half (~3.6
  fps at 240 MHz CPU). Hardware-verified with this DMA path on ESP32-S3
  (XTAL 40 MHz, 80 MHz SPI): ~8.0 ms/frame for both 129,600-byte color halves
  (3.6 ms + 4.3 ms). Use `write_dma` (or
  `LcdPanel.tx_color_dma`) for large color buffers. DMA uses GDMA TX channels 2
  (SPI2) and 3 (SPI3); I2S owns channels 0 and 1. PSRAM DMA uses 16-byte
  external-memory blocks (`GDMA_OUT_CONF1.ext_mem_bk_size=0`, within the
  64-byte PSRAM burst cap) and writes back cache blocks sized at runtime from
  `EXTMEM_DCACHE_BLOCKSIZE_MODE` (the DCache block mode set by
  `boot.configure_caches` `CacheConfig.data_block_mode`); the caller provides
  the 96-byte descriptor region. Completion polls
  `SPI_TRANS_DONE` up to 1,000,000 reads per phase. CS is a GPIO driven by the
  service when passed, or caller-managed with `.None`. Polled waits halt after
  200,000 polls with `Timeout`. No RX DMA yet. The async path uses the
  `SPI2`/`SPI3` level interrupt source (21/22 on ESP32-S3; `spi_periph.c` has
  no separate S3 SPI DMA source), for example CPU IRQ 18 on ESP32-S3, level 1,
  free beside tick 6/15 and cross-core 0; the application owns the `std.port`
  handler/routing and the root holding `SpiDmaTransfer`.
- GPIO routing: `SPI2` uses the FSPI signals (`FSPICLK/FSPID/FSPIQ/FSPIWP/FSPIHD`),
  `SPI3` uses the `SPI3_*` signals. `source_hz` must match the selected clock
  source (default 80 MHz PLL for `mst_clk_sel=1`).

### `lcd.blood` — `LcdPanel`

- `LcdPanelConfig { host, cs, dc, cmd_bytes = 4, dc_cmd_high = false,
  dc_data_high = true, quad_color = false }`,
  `LcdError { Spi(SpiError), Gpio(GpioError), InvalidConfig }` (underlying
  transport error is preserved).
- `service LcdPanel`:
  - `tx_param(cfg, cmd: u32, data)` — command word big-endian in
    `cmd_bytes` bytes on one line, then parameter bytes.
  - `tx_color(cfg, cmd, pixels)` — command on one line, then pixel bytes
    using four data lines when `quad_color` (polled transfer).
  - `tx_color_dma(cfg, cmd, data_addr, bytes, desc_addr)` — command on one line,
    then `bytes` at `data_addr` streamed through `Spi.write_dma` (or
    `Spi.write_command_dma` when `dc` is `.None`, keeping hardware CS low
    across command and pixels; quad when `quad_color`); `desc_addr` is the
    96-byte DMA descriptor region. Fails `InvalidConfig` when `bytes == 0`;
    transport errors are preserved as `LcdError.Spi`.
  - `tx_color_dma_start(cfg, cmd, data_addr, bytes, desc_addr) -> SpiDmaTransfer`
    — same command phase with GPIO CS held low, then starts
    `Spi.write_dma_begin` with `cfg.cs`. Ownership is handed to the returned
    transfer state, whose final `spi_dma_irq_step` raises CS; a command or
    start failure raises CS before failing. The caller drives
    `spi_dma_irq_step`.
  - `rx_param(cfg, cmd, mut out)` — command then read parameter bytes.
  - `wait_idle(cfg) -> bool` — true when the config is valid and the polled
    transport has no pending transfer (false for an invalid config).
- Pure helper `lcd_cmd_bytes(cmd, cmd_bytes) -> [u8; 4]`.
- `layer LcdPanel.Esp32: LcdPanel needs { Spi, Gpio }` drives CS/DC through
  `Gpio` and transfers through `Spi` with CS held across phases. When `dc` is
  `.None`, command and parameter/pixel phases go through one
  `Spi.write_command` (and `rx_param` through `Spi.read_command`) with `cfg.cs`
  passed to `Spi`, so a platform SPI layer can own hardware CS across both
  phases. `tx_color_dma` with `dc = .None` uses `Spi.write_command_dma` for the
  same continuous hardware-CS command+DMA transaction. This matches the
  ST77916 QSPI and CO5300 AMOLED command encodings used by BSP: 4-byte
  big-endian commands, quad color phase. With a real `dc` pin, `tx_color_dma`
  owns GPIO CS with `Gpio` throughout, while `tx_color_dma_start` passes
  `cfg.cs` to `write_dma_begin` so the returned transfer state takes over CS
  and raises it on final completion.
- Limit: `tx_color_dma` requires non-zero `bytes` and inherits `Spi` DMA
  alignment/range limits (`data_addr` 16-byte aligned in PSRAM, 96-byte
  internal descriptor region); polled transfers inherit the polled `Spi` limit.
  `wait_idle` checks config only; async completion is driven by
  `spi_dma_irq_step` on the transfer state rather than a driver callback.

### `i2s.blood` — `I2s`

- Constants `I2S_PORT_0`, `I2S_PORT_1`, `I2S_MAX_DMA_BYTES` (4092),
  `I2S_TX_WAIT_POLLS` (1,000,000), `I2S_TX_RING_MAX_DESCS` (8).
- `I2sDmaBuffer { desc_addr, data_addr, bytes }` — addresses of a GDMA
  descriptor (12 bytes used, 16 bytes reserved by `i2s_dma_buffer`) and sample
  buffer in DMA-capable RAM (for example allocated with `runtime.Heap`). Pure
  Blood has no address-of slice operation, so DMA transfers use addresses
  rather than slices.
- `I2sTxRing { desc_addr, data_addr, desc_count, buf_bytes }` — a continuous
  circular TX DMA ring. `i2s_tx_ring(desc_addr, data_addr, desc_count,
  buf_bytes)` validates it (addresses 4-byte aligned, 1..=8 descriptors,
  `buf_bytes` a non-zero multiple of 4 up to 4092). Each 12-byte descriptor
  gets EOF set and links to the next, with the last linking back to slot 0.
  Slot data may be internal SRAM or PSRAM; a PSRAM ring requires 64-byte-aligned
  slots and a DCache writeback by the caller after each refill.
- `I2sConfig { port, sample_rate_hz, data_bits, slot_bits, mclk_multiple,
  ws_width, left_align, msb_shift, big_endian, ws_pol, mclk, bclk, ws, dout,
  din }` (standard Philips mode, master).
- `I2sError { InvalidPort, InvalidPin, InvalidConfig, InvalidBuffer, Timeout }`.
- `service I2s`:
  - `configure_tx(cfg)` / `configure_rx(cfg)` — configures clock (always-on
    40 MHz XTAL fractional divider; CLK160 is not enabled by the bare runtime,
    with the ESP-IDF small-division-first clock programming sequence), slot,
    two-slot TDM control, GPIO matrix pins, applies update and starts the
    channel.
  - `start_tx(port, buf)` / `start_rx(port, buf)` — resets the TX module/FIFO
    and the selected GDMA channel, writes the descriptor, updates and starts
    I2S TX (matching ESP-IDF `i2s_tx_channel_start`), on GDMA channel `port`
    (TX out channel / RX in channel, peripheral select 3 = I2S0, 4 = I2S1).
    Enabling GDMA releases the module reset bit (which defaults asserted on
    ESP32-S3) without pulsing it, and sets the shared register clock, so
    another channel such as SPI display DMA can be active concurrently.
  - `start_ring_tx(port, ring)` — builds the circular descriptor list, resets
    the TX module/FIFO and GDMA channel once, starts the GDMA link, updates and
    starts I2S TX. Unlike `start_tx`, the transfer keeps running across slots;
    the caller refills a slot after GDMA reports its EOF. Fails `InvalidBuffer`
    for an invalid ring and `Timeout` (after stopping TX) if update stalls.
  - `tx_ring_eof_slot(port, ring)` — decodes `GDMA_OUT_EOF_DES_ADDR` into the
    latest completed ring slot index (`Option<u32>`), or `None` before the
    first EOF, for an invalid port/ring, or when the address is outside the
    ring. Callers poll this with a yield between checks and should expect
    multiple slot completions to advance the register (matching the old IDF
    GDMA EOF event).
  - `write_tx(port, samples, buf)` — Blood-native streaming TX helper: copies
    interleaved `[i16]` stereo samples (even count, <= `buf.bytes`, <= 4092
    bytes) into `buf.data_addr` as little-endian packed 32-bit words, writes
    the descriptor, starts TX, and polls GDMA completion (up to
    `I2S_TX_WAIT_POLLS` = 1,000,000 status reads; fails `Timeout` if not
    complete, stopping the TX channel and GDMA link before returning so the
    caller can reuse the region). `buf.data_addr` and `buf.desc_addr` must be
    4-byte aligned. The caller provides the DMA region once; no
    address-of-slice is needed.
  - `wait_tx(port, max_polls)` — polls TX completion up to `max_polls` reads;
    true when complete, false if still busy/invalid port. `tx_done(port)` is
    the single non-blocking status check.
  - `tx_done(port)` / `rx_done(port)` — latch completion status from GDMA.
  - `stop_tx(port)` / `stop_rx(port)` — stop channel and GDMA link, clear
    status.
- DMA allocation: use `i2s_dma_buffer(base, size) -> Option<I2sDmaBuffer>` to
  split one 4-byte-aligned DMA-capable RAM region into the 16-byte descriptor
  at `base` and sample bytes at `base + 16` (bytes capped at 4092 and rounded
  down to 4). Allocate that region once from a fixed-region allocator such as
  `runtime.Heap` over linker-reserved internal DRAM (for example the app's
  linker script can reserve a small DMA region/heap window disjoint from
  `.bss` and stack); then reuse the returned `I2sDmaBuffer` for every
  `write_tx` chunk. Driver layers hold no hidden DMA buffers or global state.
- Pure helpers: `i2s_base(port)`, `i2s_dma_buffer(base, size)`,
  `i2s_tx_ring(desc_addr, data_addr, desc_count, buf_bytes)`,
  `i2s_clk_div(sample_rate_hz, mclk_multiple)`, `i2s_clk_div_word(div)`,
  `i2s_slot_conf0(cfg)`, `i2s_slot_conf1(cfg, bclk_div)`, `i2s_bclk_div(cfg)`.
  `i2s_clk_div(sample_rate_hz, mclk_multiple)` computes the 40 MHz XTAL
  fractional divider fields.
- `layer I2s.Esp32: I2s needs { soc.Mmio }`.
- Limit: one descriptor per one-shot transfer (max 4092 bytes, multiple of 4)
  or a circular ring of 1..=8 slots; standard mode master only (no
  TDM/PDM/slave/full-duplex sync); clock source is the always-on 40 MHz XTAL.
  Ring completion is polled through the GDMA EOF descriptor register; no
  interrupt handler is installed by the driver.

### `ledc.blood` — `Ledc`

- Constants `LEDC_TIMER_COUNT` (4), `LEDC_CHANNEL_COUNT` (8),
  `LEDC_APB_HZ` (80 MHz).
- `LedcTimerConfig { timer, duty_bits, freq_hz, source_hz }`,
  `LedcChannelConfig { channel, timer, pin, idle_high }`,
  `LedcError { InvalidTimer, InvalidChannel, InvalidPin, InvalidConfig }`.
- `service Ledc`: `configure_timer(cfg)`, `configure_channel(cfg)`,
  `set_duty(channel, duty)`. Free helper
  `set_duty_percent(channel, percent, duty_bits)` needs `Ledc`.
- Pure helpers: `ledc_duty_max(duty_bits)`,
  `ledc_divisor(source_hz, freq_hz, duty_bits) -> Option<u32>`,
  `ledc_timer_conf(...)`, `ledc_channel_conf0(...)`.
- `layer Ledc.Esp32: Ledc needs { soc.Mmio }` uses low-speed group, APB clock,
  fixed-point 8.8 divider, routes `LEDC_LS_SIG_OUT<n>` to the channel pin.

### `adc.blood` — `Adc`

- `AdcUnit { Adc1, Adc2 }`, `AdcAtten { Db0, Db2_5, Db6, Db12 }`,
  `AdcChannel { unit, channel, atten = Db12 }`, `ADC_CHANNEL_COUNT` (10),
  `AdcError { InvalidChannel, InvalidConfig, Timeout }`.
- `service Adc`: `configure(ch)` (powers SAR block and runs a warm-up
  conversion), `read_raw(ch) -> u32` (one 12-bit raw conversion).
- Pure helpers: `adc_atten_value(old, channel, atten)`,
  `adc_meas_ctrl(en_pad, start_force, start_sar)`.
- `layer Adc.Esp32: Adc needs { soc.Mmio }` uses the RTC controller in SENS
  registers; polls `MEAS_DONE_SAR` up to 200,000 reads.
- Limit: raw 12-bit codes only; calibration/voltage conversion is the caller's
  responsibility. ADC2 arbiter/calibration bits are not programmed.

### `timer.blood` — `HwTimer`

- `HwTimerId { group: 0..1, timer: 0..1 }`, `HwTimerConfig { divider,
  auto_reload, use_xtal }`, `HwTimerError { InvalidGroup, InvalidTimer,
  InvalidConfig }`.
- `service HwTimer`: `configure(id, cfg)`, `start(id, value)`, `stop(id)`,
  `read(id) -> u64`, `set_alarm(id, value)`, `disable_alarm(id)`,
  `clear_alarm(id)`.
- Pure helpers: `hw_timer_base(group)`, `hw_timer_valid(id)`,
  `hw_timer_config_word(divider, auto_reload, use_xtal)`.
- `layer HwTimer.Esp32: HwTimer needs { soc.Mmio }` drives TIMG0/TIMG1
  general-purpose 54-bit timers (`INCREASE`, divider 2..65536, software load,
  alarm compare/status clear).
- Limit: no interrupt enable/registration in the driver; wire the alarm source
  through `soc.interrupt` + `runtime.InterruptTable`. Delays use `runtime.Time`
  (`runtime.delay_ms` / `delay_us`), not this timer.

### `usb_serial.blood` — `UsbSerial`

- `service UsbSerial`: `write(data) -> u64`, `read(mut out) -> u64`,
  `tx_ready() -> bool`, `rx_ready() -> bool`, `flush()`.
- Pure helpers `usb_serial_rx_available(ep1_conf)`,
  `usb_serial_tx_free(ep1_conf)`.
- `layer UsbSerial.Esp32: UsbSerial needs { soc.Mmio }` implements polled
  USB-Serial/JTAG EP1 FIFO reads/writes and `WR_DONE` flush.

### Delays and IRQs

- Blocking delays come from `runtime.Time` (`runtime.delay_us`/`delay_ms`).
  Drivers do not duplicate a delay service.
- Interrupt registration is owned by `runtime.InterruptTable`; peripheral
  source routing is `soc.interrupt` (`intr_route`, `intr_disconnect`,
  `intr_is_pending`). GPIO trigger selection/status/clear are on `Gpio`.
  The live ISR entry wiring lives in the `esp32s3` integration.

## Composition and intentional differences from ESP-IDF

- All capabilities are Blood services/layers with typed `fails` errors;
  there are no C handles, global driver tables, or event queues.
- Driver state is caller-owned (`LcdPanelConfig`, `HwTimerId`,
  `I2sDmaBuffer`, DMA `data_addr`/`desc_addr` regions, `GpioConfig`), so fake
  layers can replace hardware in BSP host tests and no global mutable state
  exists in the package.
- `I2c`, polled `Spi`, and `I2s` transfers are synchronous and polled; there is
  no internal transaction queue, and callers pass explicit port/host selectors.
  `Spi.write_dma`/`LcdPanel.tx_color_dma` poll GDMA/SPI completion
  synchronously.
- `I2s`, `Spi.write_dma`, and `LcdPanel.tx_color_dma` use DMA addresses rather
  than pointers/slices because pure Blood has no address-of operator; `I2s`
  supports one descriptor per call, `Spi` chains descriptors internally.
- `Adc` returns raw 12-bit values; attenuation calibration is caller-side.
- `LcdPanel` speaks 32-bit LCD command words and explicit DC/CS pins instead
  of ESP-IDF's `esp_lcd_panel_io` handle; `wait_idle` is synchronous.

## Live integration (ESP32-S3)

The `PureBloodedESP32S3` package provides the live `soc.Mmio` layer and `runtime.Cpu`,
`runtime.Time`, `runtime.Console` layers. A device program composes drivers by
providing those plus the needed `drivers.*.Esp32` layers, for example:

```blood
provide { soc.Mmio.Live, drivers.Gpio.Esp32, drivers.I2c.Esp32,
          drivers.Spi.Esp32, drivers.LcdPanel.Esp32, drivers.Ledc.Esp32,
          drivers.UsbSerial.Esp32, drivers.I2s.Esp32, drivers.Adc.Esp32,
          drivers.HwTimer.Esp32, runtime.Time.Device } { ... }
```

(Exact layer names for the live runtime layers are defined in the `esp32s3`
package.) Host tests provide an in-memory `soc.Mmio` and fake service layers.
