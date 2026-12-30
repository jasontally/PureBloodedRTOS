# PureBloodedRTOS

A pure-Blood embedded stack: the FreeRTOS-compatible kernel, platform packages, chip support, board support, and applications in one Blood workspace.

This repository is the monorepo for the PureBlooded components. The Blood compiler target work lives in the [jasontally/blood](https://github.com/jasontally/blood) fork (`pureblooded-target` for ESP32-S3, `riscv-port` for ESP32-C6).

## Packages

| Path | Package(s) | What it does |
| --- | --- | --- |
| `rtos/` | `purebloodedrtos` | FreeRTOS-compatible kernel, shared port, ESP32-S3 and ESP32-C6 ports |
| `platform/soc/` | `soc` | SoC memory map, clocks, cache/PSRAM, interrupt controller, raw peripheral primitives |
| `platform/runtime/` | `runtime` | startup, heap/PSRAM, panic, TLS/atomics, IRQ dispatch, clock/tick, capability-checked fixed memory, std adapters |
| `platform/drivers/` | `drivers` | Driver service interfaces and ESP32-S3 implementations: GPIO, I2C, SPI, LCD, I2S, LEDC, ADC, timers, USB-Serial/JTAG |
| `platform/boot/` | `boot` | Second-stage bootloader, flash/partition/image format and loading, recovery |
| `chips/esp32s3/` | `esp32s3` | ESP32-S3 live bindings: MMIO, CPU, time, console, interrupts, flash, boot target, PSRAM, startup |
| `chips/esp32c6/` | `esp32c6` | ESP32-C6 live bindings: MMIO, console, GPIO/I2C/SPI/I2S/GDMA, SYSTIMER, CO5300 AMOLED, CST820 touch, AXP2101 PMIC, PHY/RF/BLE |
| `bsp/` | `bsp`, `components/*`, `boards/*` | Generic board services, reusable device components, board packages (round 360×360 ESP32-S3 LCD, tall 368×448 ESP32-C6 AMOLED) |
| `apps/blood-esp32-demo/` | `blooddemo`, `blooddemocore` | ESP32-S3 demo and game: Crimson Eclipse, Crimson Synth, Ichor Skimmer |
| `apps/PureBloodedDeviceVerify/` | `purebloodeddeviceverify` | Six-check hardware verification image for the board family |
| `apps/PureBloodedAdaptiveDemo/` | `purebloodedadaptivedemo` | Device-agnostic demo layout for 360×360 and 368×448 panels |

Component READMEs live beside their packages.

## Stack layers

![PureBlooded stack layers](assets/stack.svg)

Applications are at the top and silicon is at the bottom. Arrows point to dependencies; peers share a row. The full dependency table is in [docs/stack.md](docs/stack.md).

```text
L6 APPLICATIONS
  blood-esp32-demo (ESP32-S3, RTOS)   PureBloodedDeviceVerify (ESP32-C6, RTOS)   PureBloodedAdaptiveDemo (ESP32-C6, RTOS)

L5 BOARD SUPPORT + KERNEL (peers; BSP and RTOS do not depend on each other)
  PureBloodedBSP: bsp -> Platform drivers; components tca9554/cst816/st77916/es8311;
                  boards waveshare_esp32s3_touch_lcd_1_85c + waveshare_esp32c6_touch_amoled_1_8
  PureBloodedRTOS: kernel + host sim, ESP32-S3 and ESP32-C6 ports (both verified);
                   no Platform package deps; used by all three apps

L4 PLATFORM DRIVERS + LIVE INTEGRATION LAYERS
  drivers (depends on soc + runtime)
  PureBloodedESP32S3 live layers (depends on soc + runtime + boot)
  PureBloodedESP32C6 live layers (depends on soc + runtime + boot + drivers)

L3 PLATFORM CORE
  runtime (depends on soc)                  boot (depends on soc)

L2 PLATFORM ROOT
  soc (no package dependencies)

L1 SILICON
  ESP32-S3 (dual-core Xtensa LX7, round 360x360 LCD)   ESP32-C6 (single-core RISC-V RV32IMAC, 368x448 AMOLED)

BUILD FOUNDATION
  Blood compiler fork: pureblooded-target (esp32s3) · riscv-port (riscv32imac/riscv32imafc)
  std.hw · std.target · std.port · @section
```

- Applications depend on their board package, matching chip package, Platform packages, and `rtos`.
- `bsp` depends only on Platform `drivers`. The C6 board package composes `esp32c6` directly. The S3 board package receives its live layers from the application at its root.
- `platform` and `chips` do not depend on `rtos`. `soc` is the root. `runtime` and `boot` depend on `soc`; `drivers` adds `runtime`; chip packages add `boot` (and `drivers` on ESP32-C6).
- The build foundation is the Blood compiler fork: `pureblooded-target` adds the `esp32s3` target, and `riscv-port` adds `riscv32imac` and `riscv32imafc`.

## Build and test

This is a Blood workspace (`workspace.blood`, toolchain `0.0.26`). From the repository root:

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
