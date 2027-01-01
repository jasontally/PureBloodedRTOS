[![PureBloodedBSP — Board services, components, board packages](assets/og.svg)](https://github.com/jasontally/PureBloodedRTOS/tree/main/bsp)

# PureBloodedBSP

Generic, reusable board support packages in pure Blood. This repository is
independent of any game or application. Applications depend on the board
package they use; board protocols depend only on platform driver service
interfaces from [PureBloodedPlatform](https://github.com/jasontally/PureBloodedRTOS/tree/main/platform).

## Platform status

- **Tested:** the Waveshare ESP32-S3-Touch-LCD-1.85C board with an ESP32-S3
  (dual-core Xtensa LX7) and the Waveshare ESP32-C6-Touch-AMOLED-1.8 (V2)
  board with an ESP32-C6 (single-core 32-bit RISC-V, RV32IMAC).
- Both board packages run full hardware verification; the C6 board also runs
  the adaptive demo, and the S3 board runs the Blood demo.

## Layout

| Path | What |
| --- | --- |
| [`bsp/`](bsp/docs/interface.md) | Generic board-level service interfaces and shared helpers (display, touch, audio, backlight, board lifecycle). No chip registers and no app/game logic. |
| [`components/tca9554/`](components/tca9554/docs/interface.md) | Reusable TCA9554 I/O expander component. |
| [`components/cst816/`](components/cst816/docs/interface.md) | Reusable CST816 capacitive touch controller (single-point). |
| [`components/st77916/`](components/st77916/docs/interface.md) | Reusable ST77916 QSPI panel protocol/init/window helpers. |
| [`components/es8311/`](components/es8311/docs/interface.md) | Reusable ES8311 audio codec register/init sequence. |
| [`components/es7210/`](components/es7210/docs/interface.md) | Reusable ES7210 dual-microphone ADC component. |
| [`components/pcf85063/`](components/pcf85063/docs/interface.md) | Reusable PCF85063 RTC component. |
| [`boards/waveshare_esp32s3_touch_lcd_1_85c/`](boards/waveshare_esp32s3_touch_lcd_1_85c/docs/interface.md) | Board package for the Waveshare ESP32-S3-Touch-LCD-1.85C board: pin map, component composition, board services. |
| [`boards/waveshare_esp32c6_touch_amoled_1_8/`](boards/waveshare_esp32c6_touch_amoled_1_8/) | Board package for the Waveshare ESP32-C6-Touch-AMOLED-1.8 (V2) board: 368x448 CO5300 AMOLED, CST820 touch, ES8311 audio, TCA9554 expander, AXP2101 PMIC; composes the `esp32c6` live layers. |

Board packages depend on generic platform driver services (GPIO, I2C, SPI/LCD,
I2S, LEDC, delay/clock) and never on ESP-IDF, FreeRTOS, or an application.
Driver service fakes let the board and component logic run in host tests.

## Related projects and how to use them together

| Project | Repository | Role |
| --- | --- | --- |
| PureBloodedRTOS | [jasontally/PureBloodedRTOS](https://github.com/jasontally/PureBloodedRTOS) | Kernel and ESP32-S3 / ESP32-C6 / QEMU RISC-V ports |
| PureBloodedPlatform | [jasontally/PureBloodedPlatform](https://github.com/jasontally/PureBloodedRTOS/tree/main/platform) | `soc`, `runtime`, `drivers`, `boot`, `net`, `radio`, `audio` contracts and ESP32-S3 driver layers |
| PureBloodedESP32S3 | [jasontally/PureBloodedESP32S3](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32s3) | Live ESP32-S3 layers for `soc.Mmio`, CPU, time, console, interrupts, flash, and boot |
| PureBloodedESP32C6 | [jasontally/PureBloodedESP32C6](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32c6) | Live ESP32-C6 (RISC-V) layers: MMIO, console, GPIO/I2C/SPI, CO5300 AMOLED, CST820 touch, AXP2101 PMIC, I2S |
| PureBloodedBSP | this repository | Generic board services, components, and board packages |
| blood-esp32-demo | [jasontally/blood-esp32-demo](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/blood-esp32-demo) | Complete application example using the round ESP32-S3 board package |
| PureBloodedAdaptiveDemo | [jasontally/PureBloodedAdaptiveDemo](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/PureBloodedAdaptiveDemo) | Device-agnostic demo core that fits both the round 360x360 and tall 368x448 panels |
| PureBloodedDeviceVerify | [jasontally/PureBloodedDeviceVerify](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/PureBloodedDeviceVerify) | Cross-device hardware verification image for the board family |

An application depends on a board package (for example
`waveshare_esp32s3_touch_lcd_1_85c` by Git repo + revision + path) and
provides the platform driver layers plus the board services at its root. The
board package supplies `bsp.Display`, `bsp.Touch`, `bsp.Audio`,
`bsp.Backlight`, and `bsp.Board`; see the board interface doc for the
composition example. Components can be consumed on their own when an
application needs only one device protocol.

## Build and test

This is a Blood workspace (`workspace.blood` lists `bsp`, `components/*`,
and `boards/*`). From the repository root, with Blood 0.0.29 (pinned in
`workspace.blood`):

```sh
blood check
blood test
```

Host tests use fake driver layers and need no hardware. Device integration
with the pure-Blood platform/RTOS needs the target compiler described in
[PureBloodedPlatform](https://github.com/jasontally/PureBloodedRTOS/tree/main/platform):
branch `pureblooded-target` for ESP32-S3, branch `riscv-port` for ESP32-C6, and branch `riscv64-port-v0.0.29` for QEMU RISC-V.

## Stack layers

See [Stack layers](../README.md#stack-layers) in the root README for the diagram, layer map, and dependency table.
