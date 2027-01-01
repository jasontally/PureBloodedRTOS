# PureBloodedRTOS package dependencies

Source of truth: the `package.blood` manifests in this workspace. The layered diagram in [assets/stack.svg](../assets/stack.svg) orders the packages from applications to silicon using those dependencies. Exact direct dependencies are listed below.

![PureBloodedRTOS package dependencies](../assets/stack.svg)

49 workspace packages, 120 direct build dependencies.

## Workspace layout

```text
rtos/                         package purebloodedrtos
platform/{soc,runtime,drivers,boot,net,radio,audio}/
chips/{esp32s3,esp32c6,qemu}/
bsp/{bsp,components/*,boards/*}/
apps/                         ESP32 demos/DeviceVerify + shared QEMU probe, DeviceVerify, and demo entries
```

## Dependency map

```text
ROOT PACKAGES (no dependencies)
  purebloodedrtos   kernel + host simulator + ESP32-S3/ESP32-C6 ports + QEMU RISC-V support
  soc               SoC memory map, clocks, cache/PSRAM, interrupt controller, raw peripherals
  net               pure network protocol codecs (Ethernet/ARP/IPv4/IPv6/ICMP/6LoWPAN), net.Nic seam, wired Ethernet checks; no package deps
  audio             pure-Blood MP3 decode, PCM frame assembly, and audio tables; no package deps
  blooddemocore     pure demo simulation/render core shared by apps; adaptive fit, scaling, touch/UI, silent defaults
  flac              external Blood package, pinned in package.lock

PLATFORM
  runtime           -> soc
  boot              -> soc
  drivers           -> soc, runtime
  radio             -> soc   (shared analog-I2C PHY primitives and BLE PHY helpers)

CHIPS
  esp32s3           -> soc, runtime, boot, drivers, radio
  esp32c6           -> soc, runtime, boot, drivers, radio
  qemu              -> soc, runtime, net

BSP
  bsp               -> drivers
  tca9554           -> drivers, runtime
  cst816            -> bsp, drivers
  st77916           -> drivers, runtime
  es8311            -> drivers, runtime
  es7210            -> drivers, runtime
  pcf85063          -> drivers

BOARDS
  waveshare_esp32s3_touch_lcd_1_85c
                    -> bsp, tca9554, cst816, st77916, es8311, es7210, drivers, runtime
                       test dep: soc
  waveshare_esp32c6_touch_amoled_1_8
                    -> bsp, tca9554, es8311, esp32c6, drivers, runtime, soc

APPS
  blooddemo (S3 entry)
                    -> blooddemocore,
                       waveshare_esp32s3_touch_lcd_1_85c, bsp, drivers, runtime,
                       soc, boot, esp32s3, purebloodedrtos
  purebloodedadaptivedemo (C6 entry)
                    -> blooddemocore, purebloodedrtos, bsp,
                       waveshare_esp32c6_touch_amoled_1_8, esp32c6, drivers,
                       runtime, soc
  purebloodeddeviceverify
                    -> purebloodedrtos, bsp, waveshare_esp32c6_touch_amoled_1_8,
                       esp32c6, drivers, runtime, soc, net, flac, audio, pcf85063
  purebloodeddeviceverifys3
                    -> purebloodedrtos, purebloodeddeviceverify, bsp,
                       waveshare_esp32s3_touch_lcd_1_85c, esp32s3, drivers,
                       runtime, soc, audio, pcf85063
  qemudeviceverifykit
                    -> purebloodedrtos, qemu, soc, runtime, net
  qemudeviceverify / qemusifiveudeviceverify / qemushakticdeviceverify
                    -> qemudeviceverifykit
  qemudemo          -> purebloodedrtos, blooddemocore, qemu, soc, runtime
  qemublooddemo / qemusifiveublooddemo / qemushakticblooddemo
                    -> qemudemo
  Qemu*Probe / QemuRiscvProbeKit
                    -> purebloodedrtos, qemu/QemuRiscvProbeKit
```

`blood-esp32-demo` (S3) and `PureBloodedAdaptiveDemo` (C6) are separate board/wiring entries over one adaptive source (`blooddemocore`, including its shared fit/touch/UI additions). DeviceVerify keeps separate C6 and S3 board images.

## Current app package manifests

- `blooddemo` (`apps/blood-esp32-demo/blood`) -> `blooddemocore`, `waveshare_esp32s3_touch_lcd_1_85c`, `bsp`, `drivers`, `runtime`, `soc`, `boot`, `esp32s3`, `purebloodedrtos`.
- `purebloodedadaptivedemo` (`apps/PureBloodedAdaptiveDemo`) -> `purebloodedrtos`, `blooddemocore`, `bsp`, `waveshare_esp32c6_touch_amoled_1_8`, `esp32c6`, `drivers`, `runtime`, `soc`.
- `purebloodeddeviceverify` (`apps/PureBloodedDeviceVerify`) -> `purebloodedrtos`, `bsp`, `waveshare_esp32c6_touch_amoled_1_8`, `esp32c6`, `drivers`, `runtime`, `soc`, `net`, `audio`, `pcf85063`, `flac`.
- `purebloodeddeviceverifys3` (`apps/PureBloodedDeviceVerifyS3`) -> `purebloodedrtos`, `purebloodeddeviceverify`, `bsp`, `waveshare_esp32s3_touch_lcd_1_85c`, `esp32s3`, `drivers`, `runtime`, `soc`, `audio`, `pcf85063`.
- `qemudeviceverifykit` (`apps/QemuDeviceVerifyKit`) -> `purebloodedrtos`, `qemu`, `soc`, `runtime`, `net`; thin `qemudeviceverify`, `qemusifiveudeviceverify`, and `qemushakticdeviceverify` entries depend on the kit.
- `qemudemo` (`apps/QemuDemoKit`) -> `purebloodedrtos`, `blooddemocore`, `qemu`, `soc`, `runtime`; thin `qemublooddemo`, `qemusifiveublooddemo`, and `qemushakticblooddemo` entries depend on the kit.
- QEMU probe packages (`apps/Qemu*Probe`) depend on `qemuriscvprobekit` (and `qemu` through it).

## Dependency rules

- All application packages depend on `purebloodedrtos`. Platform and chip packages do not depend on it.
- `platform` packages depend only on `soc` or nothing: `runtime` and `boot` need `soc`, `drivers` adds `runtime`, `radio` needs `soc` for `soc.Mmio` polling and holds chip-neutral radio helpers (`platform/radio/phy_i2c.blood`, `ble_phy.blood`, `scheduler.blood`), and `net` and `audio` have no package dependencies.
- Both chip packages depend on `soc`, `runtime`, `boot`, `drivers`, and `radio`; chip-specific PHY I2C register addresses, masks, and CONF2 sequencing stay in each chip package and delegate shared command/field/poll arithmetic to `radio`.
- `bsp` depends only on `drivers`. Reusable components add `runtime` where needed; `cst816` also uses `bsp`.
- Board packages compose `bsp`, components, and Platform packages. The ESP32-C6 board package also depends on `esp32c6`; the ESP32-S3 board package receives `esp32s3` from the app at its root and has only a test dependency on `soc`.
- `net` is a standalone protocol package with no package dependencies; it is consumed by `PureBloodedDeviceVerify` and `chips/qemu`. `qemu` implements `net.Nic` for QEMU virtio-net and Cadence GEM and owns the QEMU MMIO/time/UART/random live layers.
- `flac` is the only external Blood package; it is pinned in root `package.lock`.
- Device builds use the separate `jasontally/blood` compiler fork: branch `pureblooded-target` for `esp32s3`, branch `riscv-port` for `riscv32imac`/`riscv32imafc`, and branch `riscv64-port-v0.0.29` for `riscv64imac`/`riscv64imafdc`/`riscv64imafdcv` (QEMU RISC-V).
