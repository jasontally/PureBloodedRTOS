# PureBloodedRTOS

A pure-Blood embedded stack: the FreeRTOS-compatible kernel, platform packages, chip support, board support, and applications in one Blood workspace.

This repository is the monorepo for the PureBlooded components. The Blood compiler target work lives in the [jasontally/blood](https://github.com/jasontally/blood) fork (`pureblooded-target` for ESP32-S3, `riscv-port` for ESP32-C6).

> **Pre-alpha warning:** Like upstream [Blood](https://github.com/anomalyco/blood), PureBloodedRTOS is pre-alpha software under active development. This project tracks Blood closely and will rebase onto newer Blood versions frequently. Expect breaking changes between rebases, including ABI or interface changes, especially when Blood begins providing a standard-library or first-party package that replaces something implemented here. Pin exact revisions (the workspace toolchain version in `workspace.blood` and `package.lock`) for reproducible builds and expect to port code when rebasing.

## Releases

Prebuilt flash images are attached to GitHub releases:
[PureBloodedRTOS releases](https://github.com/jasontally/PureBloodedRTOS/releases).

Current pre-release: [`c6-alpha-20270101`](https://github.com/jasontally/PureBloodedRTOS/releases/tag/c6-alpha-20270101)
contains:

| Image | Board | Notes |
| --- | --- | --- |
| `adaptivedemo.bin` | ESP32-C6 Touch-AMOLED-1.8 | Ichor Skimmer / Crimson Synth adaptive demo, silent by default |
| `deviceverify.bin` | ESP32-C6 Touch-AMOLED-1.8 | DeviceVerify UART image |
| `blooddemo-s3.bin` | ESP32-S3 Touch-LCD-1.85C V2 | Blood demo / Ichor Skimmer / Crimson Synth, silent by default |
| `deviceverify-s3.bin` | ESP32-S3 Touch-LCD-1.85C V2 | DeviceVerify baseline: display, touch, mic, tone, UART; radios pending |

ESP32-S3 DeviceVerify radio/mic/tone checks are still pending.

## Screenshots

ESP32-C6 Touch-AMOLED-1.8 — Ichor Skimmer / Crimson Synth framebuffer capture
(360×360 core canvas, scaled at runtime to the 368×448 panel):

![ESP32-C6 demo frame](apps/PureBloodedAdaptiveDemo/assets/screenshot_c6.png)

ESP32-S3 Touch-LCD-1.85C V2 — device photo of the Ichor Skimmer demo:

![ESP32-S3 demo device](apps/blood-esp32-demo/shots/blood_v14_ichor_skimmer.png)

## Packages

| Path | Package(s) | What it does |
| --- | --- | --- |
| `rtos/` | `purebloodedrtos` | FreeRTOS-compatible kernel, shared port, ESP32-S3 and ESP32-C6 ports |
| `platform/soc/` | `soc` | SoC memory map, clocks, cache/PSRAM, interrupt controller, raw peripheral primitives |
| `platform/runtime/` | `runtime` | startup, heap/PSRAM, panic, TLS/atomics, IRQ dispatch, clock/tick, capability-checked fixed memory, std adapters |
| `platform/drivers/` | `drivers` | Driver service interfaces and ESP32-S3 implementations: GPIO, I2C, SPI, LCD, I2S, LEDC, ADC, timers, USB-Serial/JTAG |
| `platform/boot/` | `boot` | Second-stage bootloader, flash/partition/image format and loading, recovery |
| `platform/net/` | `net` | Pure network protocol codecs: Ethernet/ARP, IPv4/IPv6, ICMP, UDP, 6LoWPAN |
| `chips/esp32s3/` | `esp32s3` | ESP32-S3 live bindings: MMIO, CPU, time, console, interrupts, flash, boot target, PSRAM, startup |
| `chips/esp32c6/` | `esp32c6` | ESP32-C6 live bindings: MMIO, console, GPIO/I2C/SPI/I2S/GDMA, SYSTIMER, CO5300 AMOLED, CST820 touch, AXP2101 PMIC, PHY/RF/BLE |
| `bsp/` | `bsp`, `components/*`, `boards/*` | Generic board services, reusable device components, board packages (round 360×360 ESP32-S3 LCD, tall 368×448 ESP32-C6 AMOLED) |
| `apps/blood-esp32-demo/` | `blooddemo`, `blooddemocore` | ESP32-S3 demo and game: Crimson Eclipse, Crimson Synth, Ichor Skimmer (to converge with AdaptiveDemo into one demo app) |
| `apps/PureBloodedDeviceVerify/` | `purebloodeddeviceverify` | Six-check hardware verification image for the board family |
| `apps/PureBloodedDeviceVerifyS3/` | `purebloodeddeviceverifys3` | ESP32-S3 DeviceVerify baseline (display/touch/audio/UART; radios pending) |
| `apps/PureBloodedAdaptiveDemo/` | `purebloodedadaptivedemo` | Device-agnostic demo layout for 360×360 and 368×448 panels (to converge with blood-esp32-demo) |

Component READMEs live beside their packages.

## Stack layers

![PureBloodedRTOS package dependencies](assets/stack.svg)

The stack above is ordered from applications to silicon using the workspace `package.blood` dependencies: 19 packages, 55 build dependencies and 1 test-only dependency. The exact direct-edge list is in [docs/stack.md](docs/stack.md).

```text
APPS
  Demo app (planned unified: blood-esp32-demo + PureBloodedAdaptiveDemo)
    -> blooddemocore, S3 board, C6 board, bsp, drivers, runtime, soc, boot,
       esp32s3, esp32c6, purebloodedrtos
  PureBloodedDeviceVerify
    -> purebloodedrtos, bsp, C6 board, esp32c6, drivers, runtime, soc, net, flac

BOARDS
  waveshare_esp32s3_touch_lcd_1_85c -> bsp, tca9554, cst816, st77916, es8311, drivers, runtime (test: soc)
  waveshare_esp32c6_touch_amoled_1_8 -> bsp, tca9554, es8311, esp32c6, drivers, runtime, soc

BSP / COMPONENTS
  bsp -> drivers
  tca9554, st77916, es8311 -> drivers, runtime
  cst816 -> bsp, drivers

CHIPS
  esp32s3, esp32c6 -> soc, runtime, boot, drivers

PLATFORM
  drivers -> soc, runtime
  runtime, boot -> soc
  net -> no package dependencies

KERNEL / SHARED
  purebloodedrtos -> no package dependencies
  blooddemocore -> no package dependencies
  flac -> external Blood package (package.lock)

BUILD FOUNDATION (separate fork: jasontally/blood)
  pureblooded-target (esp32s3) · riscv-port (riscv32imac/riscv32imafc)
  std.hw · std.target · std.port · @section
```

- Applications depend on `purebloodedrtos`, a board package, a chip package, and Platform packages. Platform and chip packages do not depend on `rtos`.
- `bsp` depends only on `drivers`. Components add `runtime` where needed. The C6 board composes `esp32c6`; the S3 board receives `esp32s3` from the app at its root.
- `net` is a standalone protocol package with no package dependencies and is used by `PureBloodedDeviceVerify`.
- `blood-esp32-demo` and `PureBloodedAdaptiveDemo` are still separate packages; the graph shows the planned unified demo app that combines them. `PureBloodedDeviceVerify` remains separate.

## Build and test

This is a Blood workspace (`workspace.blood`, toolchain `0.0.29`). From the repository root:

```sh
blood check
blood lint
blood test
```

Host tests use fake MMIO and service layers and need no hardware. Device builds need the fork compiler and sealed std store described in [platform/README.md](platform/README.md).

## Hardware

Verified boards:

- Waveshare ESP32-S3-Touch-LCD-1.85C with ESP32-S3 (dual-core Xtensa LX7).
- Waveshare ESP32-C6-Touch-AMOLED-1.8 (V2) with ESP32-C6 (single-core RISC-V RV32IMAC).

No other boards or ESP32 variants are claimed.

## License

[MIT](LICENSE)
