# Lowest-level, highest-performance programming

This is the programming model used for the Blood port (the ICHOR demo in
`../` runs it on the board). It chooses the lowest practical layer that keeps
all board capabilities (including Wi-Fi/BLE) working, and the fastest path for
the display/audio/storage.

## 1. Choice of runtime layer

| Layer | Use it? | Why |
|---|---|---|
| Custom bare-metal startup + direct registers, no ESP-IDF | Only for extreme no-radio cases | You must reproduce ROM boot handoff, flash cache mapping, PSRAM init, heap, interrupt vectors and flashing images. Wi-Fi/BLE still need Espressif's binary PHY/stack blobs; not worth it for v1. |
| **ESP-IDF v6.x + `soc/`, `hal/`, `driver/` layers, FreeRTOS only where needed** | **Yes (recommended)** | Lowest practical layer that boots safely, brings up 8 MB octal PSRAM and 16 MB flash cache, provides DMA-capable heap and the radio stacks; still gives full register/LL access. |
| ESP-IDF high-level components (`esp_lcd`, `esp_codec_dev`, LVGL, Arduino) | Bring-up and reference only | Good for proving hardware; adds copies, allocations and abstraction in hot paths. Read their source, then replace hot paths. |
| Arduino-ESP32 / LVGL full-screen | No for performance baseline | Fine for a first "does the screen light up" test; not the target architecture. |

**ESP-IDF is a library and startup that you can shrink.** For a minimal
Blood app, compile only the components you use (newlib/nano, FreeRTOS or even
minimal startup, `esp_hw_support`, `esp_psram`, `esp_lcd` or direct SPI,
`driver`, `fatfs`, etc.) and avoid the network/speech components until needed.
For Wi-Fi/BLE, keep ESP-IDF's driver and binary blobs; there is no realistic
from-scratch replacement.

ESP-IDF latest stable at research time: **v6.1.1 (2026-11-16)**.

## 2. Toolchain and flashing

Tested with ESP-IDF v6.1.1, Espressif `esp-clang` 21.1.3_20260408 (under
`~/.espressif/tools/esp-clang/`), and the `esp32s3` tools installed by ESP-IDF.
Keep a backup of the factory 16 MB flash image before flashing.

```sh
brew install cmake ninja dfu-util ccache python3
mkdir -p ~/esp && cd ~/esp
git clone --recursive --depth 1 -b v6.1.1 https://github.com/espressif/esp-idf.git
cd ~/esp/esp-idf
./install.sh esp32s3        # installs xtensa-esp32s3-elf GCC toolchain + Python env
. ./export.sh               # per shell: idf.py, xtensa-esp32s3-elf-*, esptool
idf.py --version
```

Build, flash, monitor one of the official examples or the Waveshare demo:

```sh
idf.py set-target esp32s3
idf.py build
idf.py -p /dev/cu.usbmodem1101 flash monitor
```

- The board's native USB Serial/JTAG shows up as `/dev/cu.usbmodem1101` (USB
  VID `0x303a`, PID `0x1001`). It supports auto-reset/download and console.
- Manual download mode: hold **BOOT**, press and release **RESET**, release
  **BOOT**. Press **RESET** to run the firmware.
- `esptool.py` is installed in the IDF Python environment. Raw commands:
  `python -m esptool --chip esp32s3 --port /dev/cu.usbmodem1101 flash_id`,
  `write_flash`, `erase_flash`, `read_flash`.
- Do not flash the V1 factory image (`20250227` bin) on this V2 board or the V2
  image (`20261022`/XiaoZhi) on V1. The repo's `firmware/README.md` has SHA-256
  hashes and offsets (`0x0` for the merged factory image).

### Xtensa LLVM (as implemented for Blood)

- Upstream LLVM/Homebrew LLVM 23.1.8 has **no Xtensa backend**. `llc --version`
  on `/opt/homebrew/opt/llvm` lists ARM, x86, RISC-V, WebAssembly, etc., not
  Xtensa.
- Espressif's `esp-clang` (LLVM 21.1.3, installed at the path above) has the
  Xtensa backend and `llc` accepts `-mtriple=xtensa-esp32s3-unknown -mcpu=esp32s3
  -emulated-tls`. Its IR layout for Xtensa is
  `e-m:e-p:32:32-i64:64-i128:128-n32`.
- The landed Blood route does **not** need an Xtensa-enabled libLLVM.
  `blood build --target esp32s3` discovers Espressif `esp-clang` and compiles
  with `--target=xtensa-esp-unknown-elf -mcpu=esp32s3 -femulated-tls` (no
  `-fPIC`; Xtensa rejects PIC relocations). It supports `--emit ir`,
  `--emit staticlib` (with `--emit-header`) and standalone `exe` ELF
  (`--linker-script PATH`; default internal-SRAM script). The ICHOR demo
  builds a static archive linked by ESP-IDF; no host LLVM is required.
- Building a libLLVM from `espressif/llvm-project` with Xtensa + host targets
  remains an optional future route if in-process Xtensa codegen is wanted.
- Blood's canonical target triple is `xtensa-esp32s3-unknown`; the registered
  Espressif compiler triple is `xtensa-esp-unknown-elf`, and the GCC linker
  triple is `xtensa-esp32s3-elf`.

## 3. Boot, memory map and flash

- ESP32-S3 boot: ROM bootloader loads the 2nd stage bootloader from flash.
  ESP-IDF layout: bootloader at `0x0` (ESP32-S3), partition table at `0x8000`,
  application at `0x10000`. Waveshare's merged factory bin is flashed at `0x0`.
- Demo partition table (`ESP-IDF/.../partitions.csv`):
  `nvs` `0x9000`/`0x6000`, `factory` at `0x10000`/3 MB, `flash_test` FAT 528 KB,
  `model` SPIFFS 5900 KB. ~16 MB total flash.
- **SRAM (512 KB)** is fast and DMA-capable (`MALLOC_CAP_INTERNAL`). Reserve it
  for: DMA descriptors and TX/RX buffers, stacks, ISRs, hot loops and small
  render windows. Use `heap_caps_malloc(size, MALLOC_CAP_DMA | MALLOC_CAP_INTERNAL)`
  for buffers handed to SPI/I2S/SD DMA. Place time-critical ISR code in IRAM
  (`IRAM_ATTR`) so it does not wait on flash cache misses.
- **PSRAM (8 MB octal at 80 MHz)** is for framebuffers, image/font assets,
  audio decode buffers, network buffers. In the official demo, SPI DMA could
  not transmit directly from PSRAM; the driver bounced through a private
  buffer. Keep DMA TX buffers in internal SRAM and measure with the SPI
  driver's bounce cost disabled (large `max_transfer_sz` + internal buffers).
- Demo `sdkconfig` performance settings: 240 MHz CPU, octal PSRAM 80 MHz,
  16 KB instruction cache / 64 KB data cache, 64-byte data cache line,
  `CONFIG_SPIRAM_FETCH_INSTRUCTIONS` and `CONFIG_SPIRAM_RODATA` available to
  free flash cache (copy code/rodata to PSRAM; trade latency), Wi-Fi/LWIP
  allowed to allocate from PSRAM, FreeRTOS tick default 100 Hz (comment notes
  1000 Hz option).
- Both cores: 240 MHz each, 128-bit SIMD/DSP ops. ESP-IDF usually pins Wi-Fi,
  BLE and system work to core 0. Pin rendering/audio to core 1 or run a
  single-threaded main loop with interrupts + DMA when no radio work is active.
- Measure before optimizing: `idf.py size`, `esp_timer_get_time()` deltas,
  toggling a spare GPIO with a scope/logic analyzer, LX7 cycle counter
  (`CCOUNT`), and ESP-IDF's runtime stats. Keep `BLOOD_RT_*` habits in mind:
  avoid per-frame heap allocation.

## 4. Display: ST77916 over QSPI (highest bandwidth path)

Hardware and init facts are in [hardware.md](hardware.md). Programming:

1. **Use SPI2 in QSPI mode with DMA**. Official path: `spi_bus_initialize(SPI2_HOST, ...)`
   with `data0..data3 = 46,45,42,41`, `sclk = 40`, `max_transfer_sz` large
   enough for your flush window (the demo sets only 2048, which forces small
   transactions; raise it after testing DMA memory), then
   `esp_lcd_new_panel_io_spi` with `quad_mode = true`, 32-bit command phase,
   8-bit parameter phase, 80 MHz (`ESP_PANEL_LCD_SPI_CLK_HZ = 80 MHz`). If
   you write the driver yourself, the equivalent is the SPI2 QIO command
   registers plus GDMA; the HAL functions live under
   `esp-idf/components/hal/esp32s3/include/hal/spi_ll.h` and
   `.../spi_master/`.
2. **Panel init**: reset via TCA9554 EXIO2 (low 10 ms, high 50 ms). Read
   register `0x04` with QSPI read opcode `0x0B << 24 | 0x04` to choose the
   vendor init table (`ST77916.c` has the two variants). Send MADCTL and
   COLMOD (`0x55` for RGB565, `0x66` for RGB666), then the init table, sleep
   out `0x11` with 120 ms delay, display on `0x29`. Set the backlight PWM after
   the panel is initialized.
3. **Updates**: write CASET/RASET then RAMWR (`0x32 << 24 | 0x2C`); stream only
   dirty rectangles. Keep a double buffer; use the TE pin (GPIO18) or the DMA
   completion callback to avoid tearing. For a 360x360 circle, corners are
   still in the 360x360 address space; round clipping is up to the renderer.
4. **Choose RGB565** for speed and RAM unless your UI needs 18-bit gradients:
   - RGB565 full frame 259,200 bytes; at 80 MHz QSPI raw 40 MB/s -> 6.48 ms
     minimum per full frame. At 40 MHz -> 12.96 ms.
   - RGB666 388,800 bytes (3 bytes/px); at 80 MHz -> 9.72 ms; at 40 MHz ->
     19.44 ms.
   - Command overhead (CASET/RASET + 32-bit write command) and panel internal
     timing reduce these numbers. Use partial updates to stay far below the
     full-frame cost.
5. **Backlight**: GPIO5 via LEDC. Demo uses 13-bit resolution, 5 kHz, 0..100%
   mapped to duty; choose frequency above audible range if needed and keep the
   low-side MOSFET Q3 in mind (it only switches). Set to 0 for sleep.
6. **Buffer placement** (official LVGL comment): allocate draw buffers with
   `MALLOC_CAP_DMA | MALLOC_CAP_INTERNAL`; the demo uses
   `LVGL_BUF_LEN = 360*360/10` pixels per buffer (2 buffers at 16-bit =
   2 x 25,920 bytes). Larger partial buffers reduce transaction count; test
   against internal SRAM budget (512 KB total).

Avoid: full-screen copies from PSRAM to SRAM every frame, allocating per flush,
or rendering the whole screen when only a small widget changed.

## 5. Touch: CST816 (event-driven, low latency)

- Reset: TCA9554 EXIO1 low 10 ms, high 50 ms.
- Disable auto-sleep: write `1` to register `0xFE`; optionally set sleep time
  `0xF9`. Check chip ID `0xA7` (and `0xA8`/`0xA9`) once at init.
- Configure GPIO4 as input with falling-edge interrupt (external 10K pull-up
  R22). In the ISR, only signal a task/semaphore; do the I2C read from the
  task. Read 6 bytes from register `0x01` (gesture, points, X/Y). Convert to
  panel coordinates with the same rotation/mirror as MADCTL.
- I2C is shared: keep transactions short; batch RTC/expander reads in a timer
  task rather than polling in the render loop. The tactile path is
  ~1-2 ms per touch report at 400 kHz.
- For lowest power, CST816 auto-sleep can be enabled and the IRQ wakes the
  MCU; verify behavior on your panel.

## 6. Audio: ES8311 + ES7210 (V2)

- Pins: MCLK 2, BCLK 48, LRCK 38, ESP32 DOUT 47 -> ES8311, ES7210 -> ESP32 DIN
  39, PA_CTRL 15. I2S1 full-duplex in the official ESP-IDF build; Arduino uses
  I2S0. Both are GDMA-driven.
- Codec control over the shared I2C bus: ES8311 at `0x18`, ES7210 at `0x40`.
  Register sequences are in the official `es8311` / `es7210` C drivers and the
  `esp_codec_dev` component. For lowest overhead, send the init/volume
  register writes once via I2C, then stream PCM through I2S directly with
  `i2s_channel_write` / `i2s_channel_read` or the `i2s_ll` register layer;
  skip `esp_codec_dev`'s per-sample conversions in the hot path.
- Clocking: MCLK = 256 x sample rate (demo uses 16 kHz -> 4.096 MHz, master
  clock from GPIO2). ES8311 is the DAC; software volume in ES8311 registers.
  ES7210 captures microphones; the demo selects 4 channels and reads 4 x
  32-bit slots at 16 kHz for ESP-SR. Use 16-bit stereo for simple playback if
  the codec config allows; the demo's board init uses 32-bit slots because
  both codecs share the bus.
- Enable PA (GPIO15 high) after codec init/stream start, disable before stop,
  to avoid pop/click. The BOX speaker is 4 ohm 5 W; start at low volume.
- Latency/throughput: DMA buffer count x length sets latency; 16 kHz speech
  frames are 32 ms for 512 samples. Use I2S DMA ring buffers; never allocate in
  the audio callback. ESP-SR speech recognition (wake word/commands) is an
  optional software library + `model` partition (~5.9 MB in the demo), not a
  hardware block.
- Microphone echo cancellation: V2 has two analog mics wired for AEC; use
  ES7210 channel selection and ESP-SR AFE if you need it.

## 7. TF card and storage

- Use SDMMC in 1-bit mode: `clk=14`, `cmd=17`, `d0=16` (`width = 1`, D1/D2/D3
  unset in the slot config). Do not use EXIO3/CS; not needed in 1-bit SD mode.
- Default frequency 20 MHz; mount FATFS at `/sdcard`; if the card fails, format
  FAT32. No card-detect GPIO: treat mount failure as no card.
- For streaming audio, keep a reader task/timer feeding an I2S ring buffer; do
  not read whole MP3s into SRAM. Put decode/stream buffers in PSRAM, I2S DMA
  buffers in internal SRAM.
- For raw speed, SDMMC is better than SPI; confirm `max_freq_khz` for your
  card and check the short-board signal integrity before raising it.

## 8. Wi-Fi and Bluetooth LE

- Use ESP-IDF's Wi-Fi and BLE stack. On Xtensa, the PHY/baseband and parts of
  the stack are precompiled Espressif libraries; there is no practical
  from-scratch path. The radio is 2.4 GHz only, Wi-Fi 4 (802.11 b/g/n),
  Bluetooth 5 LE (no Classic).
- Prefer **NimBLE** over Bluedroid for BLE to reduce RAM; allocate network
  buffers from PSRAM where the config allows (`CONFIG_SPIRAM_TRY_ALLOCATE_WIFI_LWIP`),
  and leave internal SRAM for DMA/display/audio.
- While Wi-Fi is enabled, ADC2 cannot be used; all board ADC use is on ADC1
  (battery on channel 7). Wi-Fi and audio/speech can coexist but watch free
  internal SRAM; the official speech demo warns about audio + Wi-Fi/Bluetooth
  memory pressure.
- Antenna is fixed (ceramic or IPEX via resistor rework); no software switch.

## 9. USB, UART, I2C, GPIO

- **USB Serial/JTAG** is the default console and flasher (`CONFIG_ESP_CONSOLE_USB_SERIAL_JTAG=y`
  in the demo). `printf`/console output goes over USB; UART0 (GPIO43/44) is
  separately available on J8 if you want a second debug channel.
- USB OTG FS is available on GPIO19/20 if you need device/host (TinyUSB or
  ESP-IDF USB host/device components). Using those pins as GPIO loses USB
  flashing/console and requires manual download mode every flash.
- **I2C**: one bus at 400 kHz on GPIO10/11. Initialize `i2c_master` once and
  add devices (CST816, TCA9554, PCF85063, ES8311, ES7210) as device handles;
  use 7-bit addresses. Pull-ups are onboard 10K. Avoid long blocking polls;
  read touch on IRQ and RTC/battery on a 100 ms low-priority timer.
- **GPIO**: use ESP-IDF `gpio_config` / `gpio_set_level` or the `gpio_ll`
  layer for minimum overhead. Remember GPIO45/46 are LCD data + strapping;
  GPIO26-37 are flash/PSRAM; GPIO4/8 go through 0R links; GPIO0/3 are strap
  pins. Free pins on J7 + EXIO5..8 are listed in [hardware.md](hardware.md).
- Direct register access: ESP32-S3 TRM chapters for IO MUX/GPIO matrix, SPI,
  I2S, GDMA, interrupt matrix, cache, PMU. Use `soc/gpio_reg.h`,
  `soc/spi_reg.h`, `soc/i2s_reg.h`, `soc/gdma_reg.h`, etc., and
  `REG_WRITE/REG_SET_BIT` macros. All MMIO accesses must be `volatile` with
  appropriate barriers; treat cache-backed flash/PSRAM addresses and DMA
  buffers carefully (internal SRAM only for DMA, flush cache for shared
  buffers). Do not use naive busy-wait delays for peripheral timing; use the
  hardware or `esp_rom_delay_us`.

## 10. Battery, RTC, low power

- Battery: ADC1 channel 7 (GPIO8) with 12 dB attenuation + `adc_cali` curve/line
  fitting. Official factor: `Vbat = mV * 3.0 / 0.9945` (volts after /1000).
  Sample with oversampling/averaging; don't sample during Wi-Fi TX peaks.
  Charger status is LED-only, not readable by the MCU.
- RTC: PCF85063 over I2C; set time in BCD; alarm/timer registers accessible.
  RTC_INT lands on TCA9554 EXIO4. The expander INT pin only reaches GPIO0
  through unpopulated R47 (default R47 is GPIO0's 10K pull-up), so an RTC
  alarm cannot directly wake the ESP32; use the ESP32 RTC timer or a GPIO
  wake source (touch IRQ GPIO4 is an RTC GPIO) and read the RTC when awake.
  Keep the RTC backup cell fitted to retain time.
- Deep sleep: turn backlight off, put panel in sleep (`0x10`), mute/disable PA
  (GPIO15 low), stop audio, release/leave I2C devices as desired; configure
  RTC timer/GPIO/ULP wake. Remember the 3.3 V buck and charger still draw
  quiescent current; measure board sleep current, not just the SoC datasheet.
- ULP-RISC-V coprocessor is available on ESP32-S3 for very low power polling
  (e.g., button/touch or sensor wake), but display/audio are off in that mode.

## 11. Security and production settings

- Secure Boot v2, flash encryption, eFuse, HMAC/DS keys: not enabled by
  default on this board; enabling them is one-way in eFuse. Plan key
  management and OTA/partition layout before enabling. Do not burn eFuse on a
  development board without a recovery plan.
- Keep factory bootloader/firmware backups (`esptool read_flash` for all 16 MB)
  before erasing, including the official factory test/voice firmware.

## 12. Debug and profiling checklist

- Console over USB Serial/JTAG (`idf.py monitor`), plus UART0 on J8 if needed.
- Built-in USB JTAG (OpenOCD/GDB) works over the same USB cable; `idf.py
  openocd` / `idf.py gdb` (or gdbinit generated by IDF).
- `idf.py size` / `idf.py size-components` for RAM/flash; `esp_timer_get_time()`
  and GPIO toggles for timing; FreeRTOS runtime stats; logic analyzer on TE,
  LCD_SCK, I2S_BCK.
- Avoid **editing the generated/ignored build output**; keep switches in the
  ESP-IDF config and measure changes with the serial profile.
- Current references: [jasontally/blood](https://github.com/jasontally/blood)
  branch `pureblooded-target`, the demo firmware in
  [blood-esp32-demo](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/blood-esp32-demo), and the
  PureBlooded platform/RTOS/BSP repositories listed in its README.
