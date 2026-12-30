# Hardware

Sources: Waveshare official docs `docs.waveshare.com/ESP32-S3-Touch-LCD-1.85C`,
repo `waveshareteam/ESP32-S3-Touch-LCD-1.85C` (V1/V2 schematics, Arduino and
ESP-IDF demos), and Espressif `ESP32-S3 Series Datasheet v1.6`.

## 1. SoC, memory, radios

| Item | Detail |
|---|---|
| SoC | ESP32-S3R8 (in-package 8 MB octal PSRAM) |
| CPU | Dual-core Xtensa LX7 32-bit, up to 240 MHz; 128-bit data bus and SIMD/DSP instructions; single-precision FPU |
| Internal memory | 512 KB SRAM, 384 KB ROM, 16 KB RTC SRAM |
| PSRAM | 8 MB octal SPI, configured at 80 MHz (`CONFIG_SPIRAM_MODE_OCT`, `CONFIG_SPIRAM_SPEED_80M`) |
| Flash | 16 MB `W25Q128JVSI` quad SPI on SPI0/1 (demo sets QIO flag, 80 MHz) |
| Crystal | 40 MHz main crystal (Y1); separate 32.768 kHz crystal (Y2) for the PCF85063 RTC |
| Wi-Fi | 2.4 GHz 802.11 b/g/n, 20/40 MHz bandwidth, onboard ceramic antenna or IPEX1 U.FL via 0R rework |
| Bluetooth | Bluetooth 5 LE only (no Classic Bluetooth) |
| USB | USB 2.0 OTG Full-Speed controller + USB Serial/JTAG controller, both on GPIO19/20 |
| Peripherals | SPI0/1, SPI2/3, I2C x2, I2S x2, UART x3, TWAI (CAN), SD/MMC host, LCD interface, camera interface, GDMA, RMT, PCNT, LEDC PWM, MCPWM, ADC1/ADC2 (12-bit SAR), touch sensor, temperature sensor, timers, watchdog, ULP coprocessor |
| Security | Secure Boot, flash/PSRAM encryption, HMAC, Digital Signature, SHA, AES, RSA accelerators, true RNG (all optional; not enabled by default) |

Notes:

- **GPIO26..32 are flash pins**, and **GPIO33..37 are octal PSRAM pins** (SPIIO4..7
  and DQS). They are not available on headers.
- ADC2 is shared with the Wi-Fi radio and is not available while Wi-Fi is
  enabled. Battery sensing uses ADC1 channel 7, so it is safe with Wi-Fi.
- The ESP32-S3 GPIO matrix can route most digital peripherals to most pins, but
  on this board many pins are already wired to onboard parts.

## 2. Revision V1 vs V2

Waveshare docs: V1 was discontinued 2026-01-30 and replaced by V2. Current
`-BOX-EN` stock is V2.

| Component / pin | V1 | V2 |
|---|---|---|
| Audio DAC | PCM5101APWR | **ES8311** (I2C address `0x18`) |
| Audio ADC / mic front end | none (I2S MEMS mic) | **ES7210** (I2C address `0x40`) |
| Speaker amplifier | NS8002 | **NS4150B** (CTRL driven by PA_CTRL) |
| Microphones | one MEMS digital microphone (ICS-43434) | dual analog microphones with echo-cancellation circuit |
| Recording | mono | stereo / echo cancellation support (ES7210 4-channel ADC) |
| Volume | analog trim knob | software (ES8311 digital volume; PA enable GPIO15) |
| GPIO2 | MIC_WS (mic word select) | I2S_MCLK (codec master clock) |
| GPIO10 | (docs say NC; V1 schematic ties the I2C bus here) | SCL |
| GPIO11 | (docs say NC; V1 schematic ties the I2C bus here) | SDA |
| GPIO15 | MIC_SCK (mic clock) | PA_CTRL (amplifier enable, active high) |
| GPIO38 | I2S_LRCK | I2S_LRCK |
| GPIO39 | MIC_SD | MIC_SD (ES7210 SDOUT -> ESP32 DIN) |
| GPIO47 | I2S_DIN | I2S_DIN (ESP32 DOUT -> ES8311 DAC) |
| GPIO48 | I2S_BCK | I2S_BCK |
| Identify | factory image/board sticker V1 | `Rev2.0` silkscreen, V2 sticker, factory UI prints `Rev2.0`, I2C devices `0x18` and `0x40` present |

Everything else (display, touch, I2C bus, expander, TF card, RTC, power,
USB/UART headers, J7 header) is the same between V1 and V2 unless noted below.

## 3. V2 pin map

### Display (ST77916, 1.85" round TFT, 360x360, 262K colors)

| Signal | ESP32-S3 pin | Notes |
|---|---|---|
| LCD_SCK | GPIO40 | QSPI clock |
| LCD_SDA0 | GPIO46 | QSPI IO0; also strapping pin, do not disturb at reset |
| LCD_SDA1 | GPIO45 | QSPI IO1; also strapping pin (VDD_SPI voltage) |
| LCD_SDA2 | GPIO42 | QSPI IO2 |
| LCD_SDA3 | GPIO41 | QSPI IO3 |
| LCD_CS | GPIO21 | QSPI chip select |
| LCD_TE | GPIO18 | tearing-effect input from panel |
| LCD_RST | TCA9554 EXIO2 | active low, driven through I2C expander |
| BL_PWM | GPIO5 | backlight low-side MOSFET Q3 gate; PWM (demo: LEDC 13-bit, 5 kHz, 0..100%) |
| LEDA / LEDK | 3V3 / switched | backlight anode 3V3, cathode through R15 10R and Q3 |

Panel details (from official `main/LCD_Driver/` code):

- Controller: ST77916. Resolution 360x360, no offset.
- QSPI opcodes used by the driver: parameter write `0x02 << 24 | cmd`,
  color write `0x32 << 24 | 0x2C` (RAMWR), read `0x0B << 24 | cmd`.
- Pixel formats: `bits_per_pixel = 16` -> COLMOD `0x55` (RGB565, 2 bytes/px);
  `bits_per_pixel = 18` -> COLMOD `0x66` (RGB666, stored as 3 bytes/px).
- MADCTL controls BGR bit, X/Y mirror and axis swap; CASET/RASET select the
  partial window; RAMWR then streams pixels.
- The official driver reads register `0x04` over QSPI and selects one of two
  vendor init tables (`vendor_specific_init_new` in `ST77916.c`; the default in
  `esp_lcd_st77916.c`). Keep the table that matches your panel batch; changing
  it can produce a white or garbled screen.
- SPI2 (`SPI2_HOST`) is used with `quad_mode = true`, 32-bit command phase,
  8-bit parameter phase; demo header asks for 80 MHz (`ESP_PANEL_LCD_SPI_CLK_HZ
  = 80 * 1000 * 1000`, comment says 40 MHz is typical).
- Backlight turn-on: set duty before or with enabling; demo default 80%.
- FPC is a 39-pin 0.3 mm connector (`J3`) internal to the board.

### Touch (CST816, capacitive, I2C)

| Signal | ESP32-S3 pin | Notes |
|---|---|---|
| TP_SCL | GPIO10 | shared I2C bus; 400 kHz |
| TP_SDA | GPIO11 | shared I2C bus |
| TP_INT | GPIO4 | active-low interrupt, external 10K pull-up R22; series 0R R23 to GPIO4 (remove R23 to use GPIO4 as a general pin) |
| TP_RST | TCA9554 EXIO1 | active low; demo resets low 10 ms then high 50 ms |
| I2C address | `0x15` | CST816S/CST816T compatible register set |

Touch controller facts (from official Arduino/ESP-IDF drivers):

- Data read: 6 bytes from register `0x01`: gesture (`0x01`), points (`0x02`),
  X high/low (`0x03`/`0x04`), Y high/low (`0x05`/`0x06`). Coordinates are
  12-bit fields (upper nibble mask `0x0F`). Official driver supports max 1
  point.
- Gesture codes: `0x00` none, `0x01` swipe up, `0x02` swipe down, `0x03` swipe
  left, `0x04` swipe right, `0x05` single click, `0x0B` double click, `0x0C`
  long press.
- Identification registers: `0xA7` chip ID, `0xA8` project ID, `0xA9` firmware
  version, `0x15` version.
- Auto-sleep register `0xFE` (and `0xF9` auto-sleep time). The ESP-IDF driver
  disables auto-sleep by writing `1` to `0xFE` (`AutoSleep(false)`).
- Use the falling-edge interrupt on GPIO4; read over I2C in the ISR-deferred
  task, not in the ISR itself.
- Touch coordinates are in panel orientation; apply the same mirror/swap as
  MADCTL when the display is rotated.

### I2C bus

- SCL GPIO10, SDA GPIO11. Onboard 10K pull-ups R27/R28 to 3V3.
- Demo uses 400 kHz for touch/RTC/expander; the board-init component allows
  up to 600 kHz but per-device speed is 400 kHz.
- Header `J6`: pin 1 SCL, pin 2 SDA, pin 3 3V3, pin 4 GND.

| Device | Address | Notes |
|---|---|---|
| CST816 touch | `0x15` | interrupt on GPIO4 |
| TCA9554PWR I/O expander | `0x20` | A2..A0 grounded |
| PCF85063ATL RTC | `0x51` | 32.768 kHz crystal, interrupt to EXIO4 |
| ES8311 audio codec (V2) | `0x18` | DAC/playback, optional ADC |
| ES7210 audio ADC (V2) | `0x40` | microphone capture |

### TCA9554PWR expander

Address `0x20`. Registers: `0x00` input, `0x01` output, `0x02` polarity
inversion, `0x03` configuration (0 = output, 1 = input). Official demo writes
config `0x00` at init (all outputs) and changes output register bits.

| EXIO | Function | Destination |
|---|---|---|
| EXIO1 | TP_RST | touch reset (active low) |
| EXIO2 | LCD_RST | display reset (active low) |
| EXIO3 | SD_D3 / CS | TF card D3 / SPI chip-select; unused in official 1-bit SDMMC mode |
| EXIO4 | RTC_INT | PCF85063 interrupt input; read via expander input register |
| EXIO5 | spare | J7 pin 28 |
| EXIO6 | spare | J7 pin 26 |
| EXIO7 | spare | J7 pin 24 |
| EXIO8 | spare | J7 pin 22 |

On the schematics the expander `INT` pin has an unpopulated `0R` option
(`R47`) to GPIO0; by default `R47` is a 10K pull-up on GPIO0 (BOOT), so there
is no free MCU interrupt from expander inputs (including RTC_INT). Poll over
I2C, or rework R47 to use GPIO0 as an interrupt and lose plain GPIO0/BOOT
sharing. The expander outputs are also the only way to reset the LCD and touch.

### Audio (V2)

| Signal | ESP32-S3 pin | Notes |
|---|---|---|
| I2S_MCLK | GPIO2 | master clock to ES8311 and ES7210 (demo 256 x fs) |
| I2S_BCK | GPIO48 | bit clock, shared |
| I2S_LRCK | GPIO38 | word select, shared |
| I2S_DIN | GPIO47 | ESP32 DOUT -> ES8311 DAC serial input |
| MIC_SD | GPIO39 | ES7210 ADC serial output -> ESP32 DIN |
| PA_CTRL | GPIO15 | NS4150B amplifier enable; active high |

- ES8311 at I2C `0x18`: mono DAC/playback (also has ADC/mic input, unused or
  auxiliary here). Software volume through codec registers.
- ES7210 at I2C `0x40`: 4-channel ADC. Official board config selects MIC1..MIC4
  and reads 4-channel, 32-bit-slot frames at 16 kHz for ESP-SR; board docs
  describe dual analog microphones with an echo-cancellation circuit. Check
  populated mic count on your unit.
- Official ESP-IDF demo configures I2S1 in full-duplex (TX/RX) mode; Arduino
  examples configure I2S0. Both work; pick one and keep it consistent.
- Speaker: 4 ohm 5 W (BOX version) driven by NS4150B.
- Enable PA only while playing and disable before stopping to avoid pops.
- V1, for contrast: PCM5101A (I2S BCK 48, LRCK 38, DIN 47), ICS-43434 MEMS mic
  (WS/GPIO2, SCK/GPIO15, SD/GPIO39), NS8002 amp with trim-pot volume, and no
  I2C audio devices.

### TF card

| Signal | ESP32-S3 pin | Notes |
|---|---|---|
| SD_SCK | GPIO14 | SDMMC clock / SPI SCK |
| SD_CMD | GPIO17 | SDMMC command / SPI MOSI |
| SD_D0 | GPIO16 | SDMMC D0 / SPI MISO |
| SD_D3 / CS | TCA9554 EXIO3 | absent in 1-bit SDMMC; would be SPI CS |
| SD_D1 / SD_D2 | not usable | wiki: NC; official code passes `-1` for D1/D2 |
| Card detect | not wired to MCU | no GPIO card-detect |

Official ESP-IDF code mounts FATFS via SDMMC in **1-bit mode** (clk 14, cmd 17,
d0 16), default 20 MHz, with `format_if_mount_failed = true`. FAT32 is expected.
For highest throughput keep 1-bit SDMMC (not SPI); tune `host.max_freq_khz` only
after checking the card and signal integrity.

### RTC (PCF85063ATL)

- I2C address `0x51`, 32.768 kHz crystal Y2.
- Interrupt output goes to TCA9554 EXIO4. TCA9554 INT is only reachable by
  reworking R47 (default 10K pull-up on GPIO0; 0R option unpopulated), so
  treat the RTC as I2C-polled unless you give up GPIO0.
- Battery backup header (rechargeable RTC battery per docs) with diode D2 from
  3V3; RTC keeps time when main power is removed if a backup cell is fitted.
- Register map used by the demo: `0x00` Control_1, `0x01` Control_2, `0x02`
  offset, `0x03` RAM, `0x04` seconds, `0x05` minutes, `0x06` hours, `0x07` day,
  `0x08` weekday, `0x09` month, `0x0A` year (00..99, demo adds 1970), `0x0B`..`0x0F`
  alarm, `0x10` timer value, `0x11` timer mode. Time registers are BCD.
- Demo init writes Control_1 = `0x01` (normal mode, 24h, 12.5 pF internal load
  cap, no reset).

### USB, UART, headers

| Header | Pinout |
|---|---|
| USB Type-C `J2` | 5 V USB power into charger; D+/D- directly to GPIO20 (D+) / GPIO19 (D-); native USB Serial/JTAG + USB OTG FS |
| UART `J8` | 1 UART_RXD (GPIO44), 2 UART_TXD (GPIO43), 3 3V3, 4 GND; 499R series on TXD; 3.3 V logic |
| I2C `J6` | 1 SCL (GPIO10), 2 SDA (GPIO11), 3 3V3, 4 GND |
| 28-pin `J7` (2x14, 1.27 mm) | see next table |

Header `J7`:

| Pin | Signal | Pin | Signal |
|---|---|---|---|
| 1 | USB_5V | 2 | BAT |
| 3 | GND | 4 | GND |
| 5 | IO19 / USB D- | 6 | SCL (GPIO10) |
| 7 | IO20 / USB D+ | 8 | SDA (GPIO11) |
| 9 | 3V3 | 10 | 3V3 |
| 11 | GND | 12 | GND |
| 13 | GPIO0 | 14 | UART_TXD (GPIO43) |
| 15 | GPIO1 | 16 | UART_RXD (GPIO44) |
| 17 | GPIO3 | 18 | GPIO13 |
| 19 | TP_INT (GPIO4, via R23 0R) | 20 | GPIO12 |
| 21 | GPIO6 | 22 | EXIO8 |
| 23 | GPIO7 | 24 | EXIO7 |
| 25 | BAT_ADC (GPIO8, via R14 0R) | 26 | EXIO6 |
| 27 | GPIO9 | 28 | EXIO5 |

Caveats on J7 pins:

- GPIO4 is shared with touch interrupt through R23 0R; GPIO8 is shared with the
  battery divider through R14 0R. Remove the 0R link to use them as plain GPIO,
  and accept loss of the touch IRQ / battery sense respectively.
- GPIO10/11 are the system I2C bus. They are exposed for external I2C devices,
  not as general GPIO (the onboard devices are always connected).
- GPIO19/20 are USB. Using them as GPIO makes firmware download require manual
  download mode on every flash.
- GPIO0 is the BOOT strapping pin (button to GND). Do not load it at reset.
- GPIO3 is a strapping pin (JTAG source) and floats by default.
- EXIO5..8 are only available if the expander is initialized and its config
  register leaves those bits as outputs (or inputs).

### Power, battery, backlight, reset

| Item | Detail |
|---|---|
| USB input | 5 V via Type-C, protection diode D1 |
| Charger | ETA6098 battery charger; ISET resistor R6 82K; charge LED and power LED; charge status is not readable by the MCU (LED only on schematic) |
| Battery | 3.7 V Li-ion on MX1.25 2-pin header; battery switch SW1; power path through Q1/Q2 |
| 3.3 V rail | MP1605GTF-Z buck, up to 2 A; feedback ~3.31 V per schematic |
| Battery sense | `BAT_ADC` -> divider (200K / 100K per schematic) -> GPIO8 (ADC1 channel 7); 0R R14 in series |
| Backlight | GPIO5 PWM -> Q3 low-side switch, LEDA 3V3, LEDK via R15 10R |
| Reset | RESET button pulls CHIP_PU low; BOOT button pulls GPIO0 low |
| RTC backup | PCF85063 on I2C with separate backup header and diode D2 |

Battery voltage formula in the official firmware (`BAT_Driver.c`):

```
Vbat = calibrated_adc_mV * 3.0 / 0.9945 / 1000.0   (volts)
```

It uses `ADC1_CHANNEL_7`, `ADC_ATTEN_DB_12`, `adc_oneshot` + `adc_cali` curve/line
fitting. The `3.0` factor matches a 200K/100K divider. Verify against a meter
on your unit before trusting it for fuel gauging.

### Strapping pins (ESP32-S3 datasheet section 2.6)

| Pin | Default | Function at reset | Board use |
|---|---|---|---|
| GPIO0 | pull-up (1) | boot mode: 1 = SPI flash boot, 0 = download | BOOT button, J7 pin 13 |
| GPIO3 | floating | JTAG signal source | J7 pin 17 |
| GPIO45 | pull-down (0) | VDD_SPI voltage select | LCD_SDA1 |
| GPIO46 | pull-down (0) | boot mode / ROM message print | LCD_SDA0 |

Boot mode is GPIO0 + GPIO46: `1,x` = SPI boot (default), `0,0` = download boot,
`1,0` and `1,1` are not normal combinations (datasheet table 2-11). To enter
download mode from the buttons: hold BOOT, press and release RESET, release
BOOT. Normal flashing over USB Serial/JTAG usually resets automatically.

## 4. Capability matrix

| Capability | Present? | How to use it best |
|---|---|---|
| 1.85" 360x360 round touchscreen | Yes | ST77916 QSPI on SPI2 + CST816 I2C + touch IRQ GPIO4; TE GPIO18; backlight PWM GPIO5 |
| Speaker output | Yes (BOX) | ES8311 I2S DAC -> NS4150B -> 4 ohm speaker; PA_CTRL GPIO15; software volume |
| Microphone input | Yes, dual analog mics (V2) | ES7210 I2S ADC; echo-cancellation wiring; ESP-SR optional |
| TF card | Yes | 1-bit SDMMC (clk 14, cmd 17, d0 16), FAT32 |
| RTC with backup | Yes | PCF85063 on I2C; alarm/timer; INT via expander EXIO4 |
| Wi-Fi 2.4 GHz | Yes | ESP-IDF Wi-Fi stack (binary PHY/stack); no 5 GHz |
| Bluetooth | BLE 5 only | ESP-IDF NimBLE or Bluedroid; no Classic Bluetooth |
| Native USB | Yes, FS | USB Serial/JTAG console/flashing; USB OTG FS with TinyUSB/IDF if needed |
| Battery | Yes | Charge via ETA6098; sense via ADC1_CH7; switch; no I2C fuel gauge |
| GPIO expansion | Yes | J7 (GPIO0/1/3/4/6/7/8/9/12/13, UART, USB, I2C, EXIO5..8), J6 (I2C), J8 (UART) |
| QMI8658 IMU | **No** | Not in schematic; old wiki demo text is stale |
| Camera | **No** | Camera connector not present (SoC supports camera interface, board does not expose it) |
| Ethernet / CAN transceiver | **No** | Not on board (TWAI controller exists inside SoC but no transceiver/header) |
| Separate USB-UART bridge | **No** | Native USB Serial/JTAG only |
| Card detect / headphone jack / dedicated RTC wake pin | **No** | No card-detect GPIO; no jack; RTC_INT only via expander EXIO4 (polled; TCA9554 INT needs R47 rework to reach GPIO0) |
| Antenna selection | Rework | Onboard ceramic antenna; switch to IPEX1 U.FL J4 by moving 0R resistor per wiki |

## 5. Peripheral bandwidth and limits (estimates, verify on hardware)

| Path | Raw capacity | Practical notes |
|---|---|---|
| QSPI display 40 MHz | 20 MB/s | RGB565 frame (259,200 B): 12.96 ms (~77 fps max); RGB666 (388,800 B): 19.44 ms (~51 fps max) |
| QSPI display 80 MHz | 40 MB/s | RGB565: 6.48 ms (~154 fps max); RGB666: 9.72 ms (~103 fps max); command/setup overhead and panel timing reduce this |
| Internal SRAM | 512 KB total | Shared by heap, stacks, caches, DMA buffers; keep LCD bounce/partial buffers and ISR stacks here |
| Octal PSRAM 8 MB @ 80 MHz | Much larger, slower latency | Good for full framebuffers, assets, MP3/decoder buffers; avoid for hot ISR stack and DMA tx buffers |
| SDMMC 1-bit @ 20 MHz | ~2.5 MB/s raw | Plenty for MP3/audio playback; raise only after signal-integrity check |
| I2S 16 kHz stereo 32-bit | ~1.02 Mbit/s | Speech ring; trivial bandwidth; latency dominated by DMA buffer sizing |
| I2S 48 kHz stereo 16-bit | ~1.54 Mbit/s | Music playback |
| I2C 400 kHz | ~40 KB/s | Touch reads are 6 bytes; RTC/expander small transactions; do not put bulk data here |
| USB FS | 12 Mbit/s | Console/flashing; OTG device/host possible |

The display is the main bandwidth consumer. Render dirty rectangles, stream
with DMA, keep buffers DMA-capable, and use TE to avoid tearing.
