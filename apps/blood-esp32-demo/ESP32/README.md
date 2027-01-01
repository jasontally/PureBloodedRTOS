# ESP32-S3-Touch-LCD-1.85C-BOX-EN (Waveshare)

Research notes for making Blood target this board. Written 2026-12-23 against
Waveshare's docs, V1/V2 schematics, the official demo repository, the ESP32-S3
datasheet, and Blood 0.0.20; updated 2026-12-25 after the target and demo
implementation landed.

The ESP32 research lives here. The working compiler is the public fork
[jasontally/blood](https://github.com/jasontally/blood), branch
`pureblooded-target` (based on Blood v0.0.29), plus the demo in this repository
and the PureBlooded projects listed in its README.

## Board and machine status

| Item | Status |
|---|---|
| Board | Waveshare `ESP32-S3-Touch-LCD-1.85C-BOX-EN` (SKU 30685), ESP32-S3R8, 16 MB flash, 8 MB octal PSRAM, 1.85" 360x360 round LCD, speaker box, 3.7 V battery support |
| Hardware revision | **V2** for current stock. Waveshare discontinued V1 on 2026-01-30. Verify the V2 sticker / `Rev2.0` silkscreen / `Rev2.0` factory UI, or scan I2C for ES8311 `0x18` and ES7210 `0x40`. V1 had PCM5101 + ICS-43434 and no I2C audio chips. |
| USB device | `/dev/cu.usbmodem1101` (`/dev/tty.usbmodem1101`) is Espressif VID `0x303a`, PID `0x1001`, "USB JTAG_serial debug unit": ESP32-S3 native USB Serial/JTAG, not a USB-UART bridge. No CH34x driver needed. |
| Working compiler | Public fork [jasontally/blood](https://github.com/jasontally/blood), branch `pureblooded-target` (based on Blood v0.0.29; has the `esp32s3` target and `std.hw`/`std.target`/`std.port`/`@section`); seal its std store with `blood build --std-store DIR` and set `BLOOD_STD_STORE=DIR`. No released compiler has the target yet. |
| ESP-IDF and tools | ESP-IDF v6.1.1, Espressif `esp-clang` (21.1.3_20260408 tested; discovered under `~/.espressif/tools/esp-clang/` or set `BLOOD_CC`), Xtensa GCC toolchain, and esptool. Back up the factory 16 MB flash image before flashing. |
| Host LLVM | Homebrew LLVM 23.1.8. Its `llc` has **no Xtensa target**; the `esp32s3` target invokes Espressif `esp-clang` directly, so host LLVM is not needed for the demo build. |
| Build tools | cmake 4.5.2, ninja 1.13.2, Python 3.15.3, git, curl. |

The board is **V2**. V1 and V2 have different audio hardware and pin functions
on GPIO2/10/11/15. All pin tables here are V2 unless marked V1. Never flash a
V1 image on V2 or the reverse.

## Bottom line (implemented route)

**Implemented route (pure Blood, zero FFI):** the firmware is a standalone
pure-Blood ESP32-S3 ELF built with the `esp32s3` target (Blood 0.0.29 on the
`pureblooded-target` fork) and the PureBlooded stack (PureBloodedRTOS
kernel/port, PureBloodedPlatform `soc`/`runtime`/`drivers`/`boot`,
PureBloodedESP32S3 live layers, and PureBloodedBSP board package). It has no
C, assembly, ESP-IDF, or FFI code or libraries, no `ffi: Ffi {}` manifest
entry, and no `std.Unsafe` or `std.ffi.ForeignBuf`: fixed framebuffer, PSRAM,
and DMA memory is opened through `runtime.Memory` and `std.mem.OwnedMemory`
against a root-owned `std.mem.MemoryMap`. Keep DMA buffers, stacks, and ISRs
in internal SRAM; use 8 MB octal PSRAM for large buffers/assets.

- Blood's target table has `LlvmTarget.Esp32s3` / `TargetArch.Xtensa` (triple
  `xtensa-esp32s3-unknown`, layout
  `e-m:e-p:32:32-i64:64-i128:128-n32`). It is a **bare-metal** target
  (`TargetOsKind.None`, `ParsedEnv.Elf`, `TargetRuntime.BareMetal`,
  `CAbi.Xtensa`): 32-bit, ELF output, emulated TLS, hardware `_start` for
  standalone images.
- Supported emits are `ir`, `staticlib` (with `--emit-header`), and `exe`
  (standalone ELF with built-in linker script or `--linker-script PATH`).
  `cdylib`, `dylib`, `host_export`, LTO, PGO, and sanitizers are refused by the
  target capability table.
- Compilation uses Espressif `esp-clang` (`--target=xtensa-esp-unknown-elf
  -mcpu=esp32s3 -femulated-tls`, no `-fPIC`), discovered under
  `~/.espressif/tools/esp-clang/*/esp-clang/bin` or `BLOOD_CC`; no host LLVM
  or Xtensa libLLVM is needed. The demo builds the pure-Blood ELF with
  `--linker-script blood/linker.ld`, wraps it as an ESP32-S3 image, and flashes
  it at `0x0`.
- `std.hw` exposes volatile MMIO (`std.hw.mmio_read32`,
  `std.hw.mmio_write32`, `std.hw.mmio_fence`) via `volatile_load_at` /
  `volatile_store_at` intrinsics; PureBloodedPlatform drivers use them directly
  for GPIO, I2C, SPI/DMA, LCD, audio, and other peripherals.
- Platform status: tested on the Waveshare ESP32-S3-Touch-LCD-1.85C board with
  an **ESP32-S3 (dual-core Xtensa LX7)** and the Waveshare
  ESP32-C6-Touch-AMOLED-1.8 V2 board with an **ESP32-C6 (single-core 32-bit
  RISC-V, RV32IMAC)**.

**Demo proof (S3):** the ICHOR firmware (`blood-esp32-demo/`) runs its renderer,
touch UI, RTC, battery, backlight policy, audio synth, game and panel protocol
in Blood. Latest serial profile in its README: ~80 fps ambient (~12 ms/frame),
full-duplex audio with ES7210 mic reactive input, BOOT volume overlay, ~360-460
lines of C left. The `world-flip` port reuses the same pipeline and runs
levels on the board. Remaining gaps: Wi-Fi/BLE are not yet used by a Blood app,
TF/SD storage is unused, and the bare-metal standalone linker script does not
yet boot through the ESP32-S3 ROM bootloader by itself.

## Go deeper

| File | What it covers |
|---|---|
| [hardware.md](hardware.md) | SoC, memory, V1 vs V2, complete V2 pinout, I2C/SPI/I2S buses, addresses, power/battery/RTC, boot straps, capability matrix, what the board does *not* have |
| [programming.md](programming.md) | Boot/flash layout, toolchain setup, memory and cache tuning, display/touch/audio/SD/Wi-Fi/BLE/USB/power programming at the lowest practical layer, bandwidth and performance budgets, flashing and debugging |
| [blood-port.md](blood-port.md) | Original port design plus current implementation status: target row, IR/llc pipeline, freestanding runtime, std.hw, remaining gaps |
| [resources.md](resources.md) | Official docs, schematics, datasheets, ESP-IDF references, Espressif LLVM fork, Blood compiler references |
| [pinout.csv](pinout.csv) | Machine-readable V2 pin map with V1 notes |

## Key facts that bite

- **V2 audio is I2S full duplex on shared pins**: MCLK GPIO2, BCLK GPIO48,
  LRCK GPIO38, ESP32 DOUT -> ES8311 on GPIO47, ES7210 -> ESP32 DIN on GPIO39,
  PA enable GPIO15. V1 used those pins differently and had no I2C audio codec.
- **Display is QSPI, not parallel RGB or MIPI**: CS 21, SCK 40, D0..D3
  46/45/42/41, TE 18, reset via TCA9554 EXIO2, backlight PWM GPIO5.
  GPIO45/46 are strapping pins too.
- **One shared I2C bus**: SCL GPIO10, SDA GPIO11 at 400 kHz:
  CST816 touch `0x15`, TCA9554 expander `0x20`, PCF85063 RTC `0x51`,
  ES8311 `0x18`, ES7210 `0x40`.
- **TCA9554 owns resets and card CS / RTC INT**: EXIO1 TP_RST, EXIO2 LCD_RST,
  EXIO3 SD_D3/CS, EXIO4 RTC_INT, EXIO5..8 on the 28-pin header J7.
  TCA9554 INT has an unpopulated 0R option (R47) to GPIO0; the default R47 is
  a 10K pull-up on GPIO0, so expander/RTC interrupts are not on a free MCU
  pin. Poll EXIO4 via I2C (or rework R47 and give up plain GPIO0).
- **No IMU.** The old wiki demo text mentions `QMI8658`, but neither V1 nor V2
  schematic has one. Ignore that part of the wiki.
- **TF card is 1-bit SDMMC**: CLK 14, CMD 17, D0 16. D1/D2 are not usable and
  official code does not use D3/CS. There is no card-detect GPIO.
- **Native USB only**: USB D-/D+ on GPIO19/20; USB Serial/JTAG handles flashing
  and console. There is no separate USB-UART chip.
- **Battery sense** is ADC1 channel 7 on GPIO8 through a 200K/100K divider
  (via 0R R14). Official firmware computes `Vbat = calibrated_mV * 3.0 / 0.9945`.
- **Homebrew LLVM has no Xtensa backend.** Blood emits Xtensa IR; Espressif's
  `llc` (esp-clang 21) assembles it. Do not point `BLOOD_LIBLLVM` at an
  Xtensa-only library and expect host builds to keep working.

## Current build / flash commands

```sh
# Compiler (after a compiler change)
cd /path/to/blood
blood build --dev blood.drive.main -o /path/to/blood-dev
/path/to/blood-dev build --std-store /path/to/stdstore

# Demo (standalone pure-Blood ESP32-S3 ELF)
cd /path/to/blood-esp32-demo/blood
BLOOD_STD_STORE=/path/to/stdstore /path/to/blood-dev build --target esp32s3 --opt=s \
  --linker-script linker.ld blooddemo.main -o out/blooddemo.elf
# Wrap out/blooddemo.elf as an ESP32-S3 image, then flash the image at 0x0:
esptool --chip esp32s3 -p /dev/cu.usbmodem1101 -b 115200 \
  --before default-reset --after hard-reset write-flash \
  --flash-mode dio --flash-size 16MB --flash-freq 80m 0x0 out/blooddemo.bin
```

`blood/docs/xtensa.md` and `blood/examples/esp32s3/` document the target:
CLI emits, linker-script contract, `_start`, `CAbi.Xtensa`, and backend
workarounds (`a7` frame pointer vs sixth argument, private→internal helper
rewrite, no 64-bit volatile, no PIC).

## Next steps when continuing

1. Keep the bare-metal target docs (`blood/docs/xtensa.md`,
   `blood/docs/targets.md`) and this folder in sync with target changes.
2. Use `std.hw` MMIO and PureBloodedPlatform drivers for more peripherals;
   keep the firmware free of C, assembly, FFI, and ESP-IDF code.
3. Validate Wi-Fi/BLE and TF card paths in the pure-Blood platform when a
   Blood app needs them; both are currently unused in the demo.
4. Any compiler change still goes through the repo finish gate and review gate
   (`blood/AGENTS.md`, `blood/docs/standard.md`).
