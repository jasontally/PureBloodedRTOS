# PureBlooded stack layers

Applications are at the top and silicon is at the bottom. Arrows point to dependencies; peers share a row. This map comes from the repository `package.blood` manifests and interface docs.

![PureBlooded stack layers](../assets/stack.svg)

## Monorepo layout

```text
rtos/                         package purebloodedrtos
platform/{soc,runtime,drivers,boot}/
chips/{esp32s3,esp32c6}/
bsp/{bsp,components/*,boards/*}/
apps/{blood-esp32-demo,PureBloodedDeviceVerify,PureBloodedAdaptiveDemo}/
```

## Layer map

```text
L6 APPLICATIONS
   blood-esp32-demo              PureBloodedDeviceVerify       PureBloodedAdaptiveDemo
   ESP32-S3 · RTOS               ESP32-C6 · RTOS               ESP32-C6 · RTOS
   Crimson Eclipse demo          hardware check menu         adaptive layout demo

          |                              |                              |
          v                              +--------------+---------------+
                                         v
L5 BOARD SUPPORT + KERNEL  (peers; BSP and RTOS do not depend on each other)
   PureBloodedBSP                                                PureBloodedRTOS
   bsp services  ->  Platform drivers                            kernel: scheduler, SMP, queues, timers, sync
   components    tca9554 · cst816 · st77916 · es8311             ports:  host sim · ESP32-S3 (verified) · ESP32-C6 (verified)
   boards        waveshare_esp32s3_touch_lcd_1_85c               package deps: none on Platform
                 waveshare_esp32c6_touch_amoled_1_8              port basis: Blood compiler port primitives
                                                                 used by all three apps today

          |                                                             |
          v                                                             v
L4 PLATFORM DRIVERS + LIVE INTEGRATION LAYERS
   drivers                        PureBloodedESP32S3                PureBloodedESP32C6
   depends on soc + runtime      depends on soc + runtime + boot    depends on soc + runtime + boot + drivers
   GPIO I2C SPI LCD I2S           live Mmio, Cpu, Time, Console      live Mmio, console, GPIO/I2C/SPI
   LEDC ADC timers USB-JTAG       IRQ wiring, Flash, BootTarget      CO5300 AMOLED, CST820 touch, AXP2101 PMIC
   board-facing contracts         entry/recovery, linker/startup     I2S0/GDMA, SYSTIMER, APM security, linker

          \                                 |                                 /
           +--------------------------------+--------------------------------+
                                            v
L3 PLATFORM CORE
   runtime  (depends on soc)                                     boot  (depends on soc)
   startup/link entry · heap/PSRAM · panic · TLS/atomics          second-stage pure-Blood bootloader
   IRQ dispatch · clock/tick/delay · capability-checked memory   flash/partition/image loading · recovery
   Memory/OwnedMemory over MemoryMap · std service adapters

          \                                                            /
           +------------------------------+----------------------------+
                                          v
L2 PLATFORM ROOT
   soc  (no package dependencies)
   memory map · clocks/reset · cache/PSRAM · interrupt controller · raw peripheral registers/primitives

                                          |
                                          v
L1 SILICON
   ESP32-S3  (dual-core Xtensa LX7)                    ESP32-C6  (single-core RISC-V RV32IMAC)
   Waveshare ESP32-S3-Touch-LCD-1.85C, round 360x360   Waveshare ESP32-C6-Touch-AMOLED-1.8 V2, tall 368x448

BUILD FOUNDATION (not a runtime layer)
   Blood compiler fork: pureblooded-target (esp32s3) · riscv-port (riscv32imac / riscv32imafc)
   std.hw · std.target · std.port · @section · Blood std
```

## Exact dependency table

| Layer | Repository / package | Depends on | Used by / notes |
| --- | --- | --- | --- |
| L6 app | `apps/blood-esp32-demo` · `blooddemo` | S3 board pkg `waveshare_esp32s3_touch_lcd_1_85c`, `bsp`, `drivers`, `runtime`, `soc`, `boot`, `esp32s3`, `purebloodedrtos` | ESP32-S3 only; uses RTOS tasks |
| L6 app | `apps/PureBloodedDeviceVerify` | C6 board pkg `waveshare_esp32c6_touch_amoled_1_8`, `bsp`, `esp32c6`, `drivers`, `runtime`, `soc` | ESP32-C6 only; does **not** depend on `purebloodedrtos` |
| L6 app | `apps/PureBloodedAdaptiveDemo` | C6 board pkg `waveshare_esp32c6_touch_amoled_1_8`, `bsp`, `esp32c6`, `drivers`, `runtime`, `soc` | ESP32-C6 only; does **not** depend on `purebloodedrtos` |
| L5 board support | `bsp/bsp` | Platform `drivers` | Generic board services: Display, Touch, Audio, Backlight, Board; no RTOS, ESP-IDF, chip registers or app logic |
| L5 board support | `bsp/components/*` | none (reusable components) | `tca9554`, `cst816`, `st77916`, `es8311` |
| L5 board support | `bsp/boards/waveshare_esp32s3_touch_lcd_1_85c` | `bsp`, `tca9554`, `cst816`, `st77916`, `es8311`, `drivers`, `runtime` (`soc` as test dep) | `waveshare_esp32s3_touch_lcd_1_85c`; live `esp32s3` layers are provided by the app at its root |
| L5 board support | `bsp/boards/waveshare_esp32c6_touch_amoled_1_8` | `bsp`, `tca9554`, `es8311`, `drivers`, `runtime`, `soc`, `esp32c6` | `waveshare_esp32c6_touch_amoled_1_8` (V2); composes the `esp32c6` live layer directly |
| L5 kernel | `rtos/` · `purebloodedrtos` | no package dependencies | Kernel + host sim port + ESP32-S3 and ESP32-C6 ports (both verified on hardware); uses compiler `std.hw`/`std.target`/`std.port`/`@section`; used by ESP32-S3 apps |
| L4 drivers | `platform/drivers` | `soc`, `runtime` | GPIO, I2C, SPI, LCD panel IO, I2S, LEDC, ADC, timers, USB-Serial/JTAG service interfaces |
| L4 live | `chips/esp32s3` · `esp32s3` | `soc`, `runtime`, `boot` | Live `Mmio`, `Cpu`, `Time`, `Console`, interrupts, `Flash`, `BootTarget`, entry/recovery, linker/startup |
| L4 live | `chips/esp32c6` · `esp32c6` | `soc`, `runtime`, `boot`, `drivers` | Live `Mmio`, console, GPIO/I2C/SPI, SYSTIMER, CO5300 AMOLED, CST820/CST816 touch, AXP2101 PMIC, I2S0/GDMA, APM security, linker |
| L3 core | `platform/runtime` | `soc` | startup/link entry, heap/PSRAM, panic, TLS/atomics, IRQ dispatch, clock/tick/delay, capability-checked fixed memory (`Memory`/`OwnedMemory`), std service adapters |
| L3 core | `platform/boot` | `soc` | second-stage Blood bootloader, flash/partition/image format and loading, boot-time startup, recovery |
| L2 root | `platform/soc` | none | memory map, clocks/reset, cache/PSRAM, interrupt controller, raw peripheral primitives; no heap, scheduler or drivers |
| L1 silicon | ESP32-S3 | — | dual-core Xtensa LX7; Waveshare ESP32-S3-Touch-LCD-1.85C, round 360x360 LCD |
| L1 silicon | ESP32-C6 | — | single-core RISC-V RV32IMAC; Waveshare ESP32-C6-Touch-AMOLED-1.8 V2, 368x448 AMOLED |
| Build | Blood compiler fork (separate repo) | — | `pureblooded-target` branch for `esp32s3`; `riscv-port` branch for `riscv32imac`/`riscv32imafc`; `std.hw`, `std.target`, `std.port`, `@section` |

## Dependency rules

- Platform and chip packages do not depend on PureBloodedRTOS; the kernel is an application-level dependency.
- PureBloodedBSP `bsp` depends only on Platform `drivers`. Board packages compose `bsp`, components, Platform packages, and (for the C6 board) the `esp32c6` live layer.
- Live integration layers are chip-specific adapters. They depend on Platform `soc`, `runtime`, and `boot` (and `drivers` on ESP32-C6); they sit above `soc`, not below it.
- `soc` is the root; `runtime` and `boot` depend only on `soc`; `drivers` adds `runtime`; live layers add `boot` (and `drivers` on C6).
- ESP32-S3 and ESP32-C6 share the silicon row; ESP32S3 and ESP32C6 share the live-layer row; BSP and RTOS share the board/kernel row.
