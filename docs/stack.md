# PureBloodedRTOS package dependencies

Source of truth: the `package.blood` manifests in this workspace. The layered diagram in [assets/stack.svg](../assets/stack.svg) orders the packages from applications to silicon using those dependencies. Exact direct dependencies are listed below.

![PureBloodedRTOS package dependencies](../assets/stack.svg)

19 packages, 56 direct dependencies: 55 build dependencies and 1 test-only dependency.

## Workspace layout

```text
rtos/                         package purebloodedrtos
platform/{soc,runtime,drivers,boot,net}/
chips/{esp32s3,esp32c6}/
bsp/{bsp,components/*,boards/*}/
apps/{blood-esp32-demo,PureBloodedDeviceVerify,PureBloodedAdaptiveDemo}/
```

## Dependency map

```text
ROOT PACKAGES (no dependencies)
  purebloodedrtos   kernel + host simulator + ESP32-S3 and ESP32-C6 ports
  soc               SoC memory map, clocks, cache/PSRAM, interrupt controller, raw peripherals
  net               pure network protocol codecs (Ethernet/ARP/IPv4/IPv6/ICMP/6LoWPAN); no package deps
  blooddemocore     pure demo simulation/render core shared by apps
  flac              external Blood package, pinned in package.lock

PLATFORM
  runtime           -> soc
  boot              -> soc
  drivers           -> soc, runtime

CHIPS
  esp32s3           -> soc, runtime, boot, drivers
  esp32c6           -> soc, runtime, boot, drivers

BSP
  bsp               -> drivers
  tca9554           -> drivers, runtime
  cst816            -> bsp, drivers
  st77916           -> drivers, runtime
  es8311            -> drivers, runtime

BOARDS
  waveshare_esp32s3_touch_lcd_1_85c
                    -> bsp, tca9554, cst816, st77916, es8311, drivers, runtime
                       test dep: soc
  waveshare_esp32c6_touch_amoled_1_8
                    -> bsp, tca9554, es8311, esp32c6, drivers, runtime, soc

APPS
  demo (planned unified app: blood-esp32-demo + PureBloodedAdaptiveDemo)
                    -> blooddemocore, waveshare_esp32s3_touch_lcd_1_85c,
                       waveshare_esp32c6_touch_amoled_1_8, bsp, drivers, runtime,
                       soc, boot, esp32s3, esp32c6, purebloodedrtos
  purebloodeddeviceverify
                    -> purebloodedrtos, bsp, waveshare_esp32c6_touch_amoled_1_8,
                       esp32c6, drivers, runtime, soc, net, flac
```

The two demo packages (`apps/blood-esp32-demo` and `apps/PureBloodedAdaptiveDemo`) are still separate in the workspace. The graph shows the planned unified demo app that combines both sets of dependencies and capabilities. `PureBloodedDeviceVerify` stays a separate application.

## Current app package manifests

Until the demo apps converge, their direct dependencies are:

- `blooddemo` (`apps/blood-esp32-demo/blood`) -> `blooddemocore`, `waveshare_esp32s3_touch_lcd_1_85c`, `bsp`, `drivers`, `runtime`, `soc`, `boot`, `esp32s3`, `purebloodedrtos`.
- `purebloodedadaptivedemo` (`apps/PureBloodedAdaptiveDemo`) -> `purebloodedrtos`, `blooddemocore`, `bsp`, `waveshare_esp32c6_touch_amoled_1_8`, `esp32c6`, `drivers`, `runtime`, `soc`.
- `purebloodeddeviceverify` (`apps/PureBloodedDeviceVerify`) -> `purebloodedrtos`, `bsp`, `waveshare_esp32c6_touch_amoled_1_8`, `esp32c6`, `drivers`, `runtime`, `soc`, `net`, `flac`.

## Dependency rules

- All application packages depend on `purebloodedrtos`. Platform and chip packages do not depend on it.
- `platform` packages depend only on `soc`; `drivers` adds `runtime`.
- Both chip packages depend on `soc`, `runtime`, `boot`, and `drivers`.
- `bsp` depends only on `drivers`. Reusable components add `runtime` where needed; `cst816` also uses `bsp`.
- Board packages compose `bsp`, components, and Platform packages. The ESP32-C6 board package also depends on `esp32c6`; the ESP32-S3 board package receives `esp32s3` from the app at its root and has only a test dependency on `soc`.
- `net` is a standalone protocol package. It currently has no package dependencies and is consumed by `PureBloodedDeviceVerify`.
- `flac` is the only external Blood package; it is pinned in root `package.lock`.
- Device builds use the separate `jasontally/blood` compiler fork: branch `pureblooded-target` for `esp32s3`, branch `riscv-port` for `riscv32imac`/`riscv32imafc`.
