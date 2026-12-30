[![PureBloodedPlatform — soc, runtime, drivers and boot](assets/og.svg)](https://github.com/jasontally/PureBloodedRTOS/tree/main/platform)

# PureBloodedPlatform

Pure-Blood replacements for the ESP32/ESP-IDF platform stack below the RTOS:
SoC access, runtime, drivers, and bootloader. No C, assembly, FFI, or
other-language shims.

This is a Blood workspace. Consumers can depend on individual packages by
repository path/revision (tag the release for stability).

## Platform status

- **Tested:** ESP32-S3 (dual-core Xtensa LX7), on the Waveshare
  ESP32-S3-Touch-LCD-1.85C board, with the live layers from
  [PureBloodedESP32S3](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32s3).
- **In progress:** ESP32-C6 (single-core 32-bit RISC-V, RV32IMAC). Do not
  assume ESP32-C6 or other ESP32 variants are verified yet.
- The packages are host-testable with fake `soc.Mmio` and service layers.

## Packages

| Package | Direction | Responsibility | Interface |
| --- | --- | --- | --- |
| `soc` | lowest | ESP32-S3 memory map, registers, clocks/reset, cache/PSRAM, interrupt controller, raw peripheral primitives. No heap, no scheduler, no drivers. | [soc/docs/interface.md](soc/docs/interface.md) |
| `runtime` | above `soc` | Bare-metal startup/link entry, heap/PSRAM allocator, panic, TLS/atomics/thread state, interrupt dispatch registration, clock/tick/delay, capability-checked fixed memory (`Memory` / `std.mem.OwnedMemory`), and adapters for Blood `std` services. | [runtime/docs/interface.md](runtime/docs/interface.md) |
| `drivers` | above `soc` + `runtime` | Generic hardware driver service interfaces and ESP32-S3 implementations: GPIO, I2C, SPI, LCD panel IO, I2S, LEDC, ADC, timers, USB-Serial/JTAG. No board or game knowledge. | [drivers/docs/interface.md](drivers/docs/interface.md) |
| `boot` | above `soc` | Second-stage Blood bootloader, flash/partition/image format and loading, boot-time startup, recovery. Minimal dependencies; no app runtime or drivers. | [boot/docs/interface.md](boot/docs/interface.md) |

The [PureBloodedRTOS](https://github.com/jasontally/PureBloodedRTOS) kernel is
a separate project. Platform packages do not depend on the kernel; drivers
expose Blood service interfaces so an RTOS-backed layer or a bare/test layer
can be provided by the integrator. The stack is zero-FFI: fixed platform memory
(framebuffer, PSRAM, DMA) is opened through `runtime.Memory` and
`std.mem.OwnedMemory` over a root-owned `std.mem.MemoryMap`, with no `ffi: Ffi`
entry or `std.Unsafe` in applications.

## Related projects

| Project | Repository | Role in the stack |
| --- | --- | --- |
| PureBloodedRTOS | [jasontally/PureBloodedRTOS](https://github.com/jasontally/PureBloodedRTOS) | Kernel and ESP32-S3 / ESP32-C6 ports (tasks, scheduler, queues, timers, synchronization) |
| PureBloodedPlatform | this repository | `soc`, `runtime`, `drivers`, `boot` |
| PureBloodedESP32S3 | [jasontally/PureBloodedESP32S3](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32s3) | Live ESP32-S3 layers over `soc`/`runtime`/`boot` services |
| PureBloodedBSP | [jasontally/PureBloodedBSP](https://github.com/jasontally/PureBloodedRTOS/tree/main/bsp) | Generic board services, reusable device components, and the Waveshare board package |
| blood-esp32-demo | [jasontally/blood-esp32-demo](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/blood-esp32-demo) | Complete application example using the full stack |

How to use them together: an application depends on a board package from
PureBloodedBSP (which depends on these `drivers` interfaces), the platform
packages it uses, the matching live layers (PureBloodedESP32S3 or
PureBloodedESP32C6), and PureBloodedRTOS when it needs preemptive tasks. At its root it provides the
live layers and platform layers (`soc.Mmio`, `runtime.Cpu`/`Time`/`Console`,
drivers, boot, and the RTOS port), then runs the kernel or bare-metal loop.
Each package's `docs/interface.md` gives the exact services, layers, and
`provide` wiring.

## Dependency order

```text
soc -> runtime -> drivers
soc -> boot
soc + runtime + boot -> PureBloodedESP32S3 live layers
soc + runtime + boot + drivers -> PureBloodedESP32C6 live layers
drivers -> PureBloodedBSP bsp -> board packages (+ components; the C6 board also composes esp32c6)
board package + matching live layers + Platform packages + optional PureBloodedRTOS -> application
```

See [docs/stack.md](../docs/stack.md) and [Stack layers](../README.md#stack-layers) for the full dependency table.

## Build

Host checks use Blood 0.0.26 (the workspace pins `toolchain: "0.0.26"`):

```sh
blood check
blood test
```

ESP32-S3 target builds need a Blood compiler with the `esp32s3` target and
the `std.hw`, `std.target`, `std.port`, and `@section` primitives. These are
not in a released compiler yet. They are published on the public fork
[jasontally/blood](https://github.com/jasontally/blood), branch
`pureblooded-target` (based on Blood v0.0.26). Build it and seal its std store:

```sh
git clone https://github.com/jasontally/blood.git
cd blood
git checkout pureblooded-target
blood build --dev blood.drive.main -o /path/to/blood-dev
/path/to/blood-dev build --std-store /path/to/stdstore
```

Then run with that compiler and `BLOOD_STD_STORE=/path/to/stdstore`.

## Stack layers

See [Stack layers](../README.md#stack-layers) in the root README for the diagram, layer map, and dependency table.
