[![PureBloodedESP32S3 — ESP32-S3 live integration](assets/og.svg)](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32s3)

# PureBloodedESP32S3

ESP32-S3 live integration layers for the pure-Blood ESP32 platform: live
`soc.Mmio`, `runtime.Cpu`/`Time`/`Console`, interrupt wiring, `boot.Flash`,
`boot.BootTarget`, entry/recovery, and linker/startup integration.

Pure Blood, no C/assembly/FFI. This package needs a Blood compiler with the
`esp32s3` target and `std.hw`, `std.target`, `std.port`, and `@section`
primitives (no released compiler has them yet). They are published on the
public fork [jasontally/blood](https://github.com/jasontally/blood), branch
`pureblooded-target` (based on Blood v0.0.29). Clone it, check out the branch,
build the compiler, and seal its std store:

```sh
git clone https://github.com/jasontally/blood.git
cd blood
git checkout pureblooded-target
blood build --dev blood.drive.main -o /path/to/blood-dev
/path/to/blood-dev build --std-store /path/to/stdstore
```

Then build with `/path/to/blood-dev` and `BLOOD_STD_STORE=/path/to/stdstore`.

## Platform status

- **Tested:** ESP32-S3 (dual-core Xtensa LX7) on the Waveshare
  ESP32-S3-Touch-LCD-1.85C board.
- This package provides the ESP32-S3 live layers; ESP32-C6 (single-core 32-bit
  RISC-V, RV32IMAC) is supported by the live layers in `chips/esp32c6`, tested
  on the Waveshare ESP32-C6-Touch-AMOLED-1.8 V2 board.

## Interface

See [docs/interface.md](docs/interface.md) for the complete live-layer
contract, `provide` examples, interrupt wiring, startup/boot entry, linker
layouts, and hardware-verification notes. Stable contracts live in
[PureBloodedPlatform](https://github.com/jasontally/PureBloodedRTOS/tree/main/platform)
(`soc`, `runtime`, `boot`); board packages live in
[PureBloodedBSP](https://github.com/jasontally/PureBloodedRTOS/tree/main/bsp); the kernel and
port live in [PureBloodedRTOS](https://github.com/jasontally/PureBloodedRTOS).

## How it fits the stack

```text
application (blood-esp32-demo)
  -> PureBloodedBSP board package + bsp services
  -> PureBloodedPlatform runtime + drivers + boot + soc
  -> PureBloodedESP32S3 live layers (this repository: soc + runtime + boot)
  -> Blood compiler `esp32s3` target + std primitives
```

The application provides the live layers at its root:

```blood
provide {
    Mmio.Live,
    Cpu.Live,
    Time.Live,
    Console.UsbSerialJtag,
    Flash.Live,
    BootTarget.Live,
} {
    // boot, runtime adapters, and optional PureBloodedRTOS kernel
}
```

`runtime.Stdio.FromConsole` and `runtime.Clock.Runtime` from
PureBloodedPlatform stack directly over `Console` and `Time`. PureBloodedPlatform
packages do not depend on PureBloodedRTOS; the kernel is optional and provided by
the application. See the interface doc for interrupt wiring, `boot_from_flash`,
and the linker layout, and [Stack layers](../../README.md#stack-layers) in the root README for the full
layer map.

## Build

Host checks use Blood 0.0.29 (pinned in `package.blood`) with fake layers.
Device builds need the fork compiler and sealed std store described above. The
package depends on the platform by Git URL and revision; see `package.blood` /
`package.lock` for the current pinned platform revision.

## Stack layers

See [Stack layers](../../README.md#stack-layers) in the root README for the diagram, layer map, and dependency table.
