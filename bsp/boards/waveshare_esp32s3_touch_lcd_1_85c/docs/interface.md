# waveshare_esp32s3_touch_lcd_1_85c interface

Status: done (package `waveshare_esp32s3_touch_lcd_1_85c`, namespace
`waveshare_esp32s3_touch_lcd_1_85c`). Pure Blood, `caps: []`, depends on
`bsp`, `tca9554`, `cst816`, `st77916`, `es8311`, and the PureBloodedPlatform
`drivers`/`runtime` services. No chip register code, no game/app code, no
ESP-IDF/FreeRTOS dependency. Targets the Waveshare ESP32-S3-Touch-LCD-1.85C
(V2 pin map; the display/touch/I2C/touch part is common with V1).

## Composition

Provide the platform driver layers (or fake layers in host tests) and the
board layers:

```blood
provide {
    drivers.Gpio.Esp32,
    drivers.I2c.Esp32,
    drivers.Spi.Esp32,
    drivers.LcdPanel.Esp32,
    drivers.Ledc.Esp32,
    drivers.I2s.Esp32,
    runtime.Time.<Device>,
    waveshare_esp32s3_touch_lcd_1_85c.Display,
    waveshare_esp32s3_touch_lcd_1_85c.Touch,
    waveshare_esp32s3_touch_lcd_1_85c.Audio,
    waveshare_esp32s3_touch_lcd_1_85c.Backlight,
    waveshare_esp32s3_touch_lcd_1_85c.Board,
} { ... }
```

The board services are `bsp.Display`, `bsp.Touch`, `bsp.Audio`,
`bsp.Backlight`, and `bsp.Board` (see `bsp/docs/interface.md`). Calling
`Board.init()` initializes display, touch, audio, backlight, and sets the
backlight to 80%. Each subsystem layer also has an idempotent `init()` for
standalone use.

## Board layers

- `Display`: configures I2C (400 kHz), resets the panel through TCA9554 EXIO2
  (low 10 ms, high 50 ms), configures SPI2 at 3 MHz to probe panel register
  `0x04`, reconfigures to 80 MHz, and runs the ST77916 V2 init sequence.
  `draw_rows(y0, y1, pixels)` expects `(y1 - y0) * 360 * 2` RGB565 bytes.
  `draw_rows_dma(y0, y1, data_addr, bytes, desc_addr)` sends the same
  CASET/RASET window commands and streams pixels through
  `drivers.LcdPanel.tx_color_dma` / `drivers.Spi.write_dma`; the caller passes
  the framebuffer address (PSRAM data addresses must be 16-byte aligned) and a
  4-byte-aligned 96-byte internal DMA descriptor region. `draw_rows_dma_start`
  sends the same commands and starts the DMA asynchronously, returning the
  platform `SpiDmaTransfer` state; the caller completes it through SPI DMA
  interrupt steps and raises CS on the final step. The caller must keep the
  framebuffer and descriptor regions unchanged until `active` is false, and
  must wait for that completion before starting another draw or reusing them.
- `Touch` layer (`runtime.Time` in its `needs` is required by
  `tca9554.reset_output`): configures I2C, resets the CST816 through TCA9554 EXIO1 (low 10 ms,
  high 50 ms), initializes CST816, configures GPIO4 input pull-up with
  falling-edge interrupt, and converts each sampled report through
  `bsp.TouchTracker`. The caller owns the tracker and passes it mutably to
  `Touch.poll`; the mutable borrow retains state across calls. `poll` reads the
  controller only after a GPIO interrupt edge or while a touch is active
  (`was_down`), so idle polling does not generate I2C traffic.
- `Audio`: configures GPIO15 amplifier control low, runs ES8311 init, verifies
  chip ID `(0x83, 0x11)`, runs ES7210 dual-mic ADC init (verifies ID
  `(0x72, 0x10)` and power-on reg `0x41`), configures I2S1 TX and RX (32 kHz,
  16-bit data in 32-bit slots, MCLK 256x, pins 2/48/38/47/39), and enables the
  amplifier. `set_amplifier` toggles GPIO15. Board helpers mirror the C6 audio
  surface: `audio_play`, `audio_capture`, `audio_set_volume`, `audio_set_mute`,
  `audio_set_microphone_gain`; `audio_i2s_config_rate(rate)` builds a config
  for callers that need 48 kHz (DeviceVerify's sweep). I2S DMA uses 8 KiB per
  direction at `AUDIO_DMA_BASE = 0x3FC8_C000`; an app linker script must
  reserve that 16 KiB window before `.rodata` (see
  `apps/PureBloodedDeviceVerifyS3/linker.ld`).
- `Backlight`: configures LEDC timer 0 / channel 0 on GPIO5 for 5 kHz, 13-bit
  duty, and applies `bsp.backlight_duty(percent)`.
- `Board`: calls `Display.init`, `Touch.init`, `Audio.init`, `Backlight.init`,
  then `Backlight.set_percent(80)`.

## Pin map constants

- I2C: port 0, SDA GPIO11, SCL GPIO10, 400 kHz, explicit `source_hz =
  40_000_000` (XTAL clock source, independent of APB/CPU frequency); devices CST816 `0x15`,
  ES8311 `0x18`, TCA9554 `0x20`, ES7210 `0x40`, PCF85063 `0x51`.
- TCA9554: EXIO1 touch reset, EXIO2 LCD reset, outputs configured `0x00`.
- Display QSPI (SPI2): SCK GPIO40, SDA0/IO0 GPIO46, SDA1/IO1 GPIO45,
  SDA2/IO2 GPIO42, SDA3/IO3 GPIO41, CS GPIO21, TE GPIO18; 360x360.
- Touch interrupt: GPIO4 (active-low falling edge).
- Backlight PWM: GPIO5, LEDC timer 0 channel 0, 5 kHz, 13-bit.
- Audio: PA_CTRL GPIO15; I2S1 MCLK GPIO2, BCLK GPIO48, WS GPIO38, DOUT GPIO47,
  DIN GPIO39; 32 kHz, 256x MCLK.

`scan_devices()` probes the five I2C addresses after the bus is configured and
returns the `BIT_*` mask (`BIT_CST816`, `BIT_ES8311`, `BIT_TCA9554`,
`BIT_ES7210`, `BIT_PCF85063`). A probe failure from the I2C driver (including a
bus-level error/NACK) is reported as an absent device (bit clear).

## Intentional differences from the legacy World Flip `Bsp` shim

- Blood-native services and layers replace the C/ESP-IDF-shaped `Bsp` service;
  there are no raw handles, `i32` return codes, or global board state.
- Display color transfer takes an explicit RGB565 slice rather than reading a
  firmware framebuffer pointer. A consumer framebuffer stays caller-owned.
- Touch is polled through `Touch.poll(mut tracker)` over the GPIO4 interrupt
  status and CST816 reports; there is no FreeRTOS touch task or queue. The
  touch state machine (down/move/up, coordinate clamp, collapsed tap) matches
  the legacy task.
- Delays use `runtime.Time`; there are no delay shims.
- The audio service configures codec, amplifier, and I2S TX/RX; DMA transfers
  use the platform `drivers.I2s` service with a fixed internal-SRAM window
  because pure Blood has no address-of-slice operation for DMA descriptors.

## Tests

Host tests in `board_tests.blood` provide fake `drivers.I2c`, `drivers.Gpio`,
`drivers.Spi`, `drivers.LcdPanel`, `drivers.Ledc`, `drivers.I2s`, and
`runtime.Time` layers and verify board bring-up, bus/pin configuration,
ST77916 init/window commands, draw validation, touch event tracking, audio
codec IDs/register sequence, device scan, and backlight policy.

This package declares host-testable board logic; hardware flashing and
on-device runs use the PureBlooded platform and live layers on an ESP32-S3
board, with a flash backup and ROM download recovery on hand. ESP32-C6
(RISC-V) board support is in the `waveshare_esp32c6_touch_amoled_1_8` package.
