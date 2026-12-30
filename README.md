[![PureBloodedRTOS — Kernel + ports for Xtensa LX7 and RISC-V](assets/og.svg)](https://github.com/jasontally/PureBloodedRTOS)

# PureBloodedRTOS

A clean-room, pure-Blood re-implementation of the FreeRTOS kernel behavior.

## Goal

Reproduce the functionality of the FreeRTOS kernel used in ESP-IDF
(V10.5.1, ESP-IDF SMP modified): tasks, scheduler, queues, semaphores, mutexes,
event groups, stream/message buffers, timers, task notifications, critical
sections, tick/timer services, and the ESP32-S3 port behavior.

Everything in this repository is pure Blood. There are no C, assembly,
other-language sources, or FFI to other languages, and no foreign shims. The
kernel, port, platform, drivers, BSP, and firmware stack all use Blood
compiler and standard-library primitives (`std.hw`, `std.target`, `std.port`,
`@section`). Behavior follows the reference unless a Blood rule requires a
difference; every difference is documented in
[docs/differences.md](docs/differences.md).

## Platform status

- **Tested:** Waveshare ESP32-S3-Touch-LCD-1.85C board with an **ESP32-S3
  (dual-core Xtensa LX7)** and Waveshare ESP32-C6-Touch-AMOLED-1.8 (V2) board
  with an **ESP32-C6 (single-core 32-bit RISC-V, RV32IMAC)**.
- Kernel tests run on the host. On ESP32-S3, the port, SMP scheduling, tick,
  interrupts, queues, notifications, timers, and context switching are
  verified on hardware. On ESP32-C6, the direct-switch port with the
  SYSTIMER/PLIC interrupt tick passed a 20-check hardware probe: startup,
  yield and context switch, preemptive time slicing, queues, task
  notifications, event groups, stream/message buffers, software timers,
  critical sections, and a 180 s smoke run at 1000 Hz.
  [Probe evidence](https://github.com/jasontally/PureBloodedESP32C6/blob/master/docs/reviews/c6-rtos-probe.md).
- Other ESP32 variants and host operating systems are not claimed.

## Status

Implemented and tested in pure Blood against the reference behavior:

- Kernel scheduler core: task create/static create, priority scheduling,
  time slicing, SMP affinity/per-core current/dual-core rules, delay and
  delay-until, tick increment and overflow delayed lists, suspend/resume,
  suspend-all/resume-all with pended ticks, delete/termination cleanup,
  priorities and mutex priority inheritance, task notifications, critical
  nesting, hooks, task tags, TLS pointers/deletion callbacks, stack metadata,
  task info/system state, idle-step cleanup, sleep-mode status.
- Lists: intrusive-index equivalent of `list.c` (sorted/end insert, O(1)
  remove, round-robin next-entry iteration).
- Queues/semaphores/mutexes: typed copy queues with back/front/overwrite,
  send/receive/peek, ISR variants, semaphore/counting/recursive mutex
  semantics, mutex holder tracking, priority inheritance and timeout
  disinheritance, reset, queue registry names/numbers/types, queue sets.
- Event groups: all FreeRTOS wait/set/clear/sync/delete behavior including the
  event-list control-bit encoding.
- Stream and message buffers: ring buffer, trigger levels, partial sends,
  message framing/4-byte length prefix, blocking send/receive with timeouts,
  reset, ISR variants, completion notifications.
- Software timers: timer properties, command queue, active/overflow timer
  lists, one-shot and auto-reload, backlog catch-up, start/reset/stop/change
  period/delete, ISR commands, pending function calls, daemon task creation.
- ESP32-S3 port over the pure-Blood target interface: per-core startup,
  interrupt-safe root access with one cross-core spinlock, context
  create/switch/destroy, tick and cross-core IRQ dispatch, blocking wrappers
  for queues, event groups, stream/message buffers, notifications, and timers.
  See [docs/port.md](docs/port.md) for the port contract and verification
  details.

## Documentation

- [docs/architecture.md](docs/architecture.md) - layers, ownership model,
  scheduling, and blocking design.
- [docs/differences.md](docs/differences.md) - all deliberate differences from
  FreeRTOS, ranked into beneficial differences and caveats.
- [docs/port.md](docs/port.md) - ESP32-S3 port design, target contract,
  stack budget, and hardware verification.
- [docs/gaps.md](docs/gaps.md) - target/stdlib capabilities landed for the pure
  Blood port and the remaining release/porting gaps.
- [docs/freertos-inventory.md](docs/freertos-inventory.md) - behavior inventory
  of the reference kernel, ESP-IDF additions, ESP32-S3 port, and test corpus.
- [docs/api-map.md](docs/api-map.md) - FreeRTOS API to Blood method mapping.
- [docs/test-plan.md](docs/test-plan.md) - upstream/ESP-IDF test mapping and
  coverage plan.
- [docs/reviews/](docs/reviews/) - architecture review records.

## Related projects

PureBloodedRTOS is the kernel and port layer. Use it with the other PureBlooded
projects:

| Project | Repository | Provides |
| --- | --- | --- |
| PureBloodedRTOS | [jasontally/PureBloodedRTOS](https://github.com/jasontally/PureBloodedRTOS) | Pure-Blood kernel (tasks, scheduler, queues, timers, synchronization) and ESP32-S3 port |
| PureBloodedPlatform | [jasontally/PureBloodedPlatform](https://github.com/jasontally/PureBloodedPlatform) | `soc` (registers/memory map), `runtime` (startup, console, time, heap, panic, interrupts), `drivers`, and `boot` |
| PureBloodedESP32S3 | [jasontally/PureBloodedESP32S3](https://github.com/jasontally/PureBloodedESP32S3) | Live ESP32-S3 layers for `soc.Mmio`, `runtime.Cpu`/`Time`/`Console`, interrupts, `boot.Flash`, and `boot.BootTarget` |
| PureBloodedBSP | [jasontally/PureBloodedBSP](https://github.com/jasontally/PureBloodedBSP) | Generic board services, reusable device components, and the Waveshare ESP32-S3-Touch-LCD-1.85C board package |
| blood-esp32-demo | [jasontally/blood-esp32-demo](https://github.com/jasontally/blood-esp32-demo) | Complete application example and game using the full PureBlooded stack on ESP32-S3 |

PureBloodedRTOS is an optional kernel layer above the compiler port primitives. ESP32-S3 applications such as `blood-esp32-demo` depend on it; `PureBloodedDeviceVerify` and `PureBloodedAdaptiveDemo` on ESP32-C6 do not. Platform packages never depend on the RTOS kernel. See [How the stack fits](#how-the-stack-fits) for the full layer map and dependency rules.

## Build and test

This is a library package (`package.blood`). From the repository root:

```sh
blood check
blood lint
blood test
blood build
```

Host kernel tests use the installed Blood compiler. Building the ESP32-S3 port
and device images needs a Blood compiler with the `esp32s3` target and the
`std.hw`, `std.target`, `std.port`, and `@section` primitives (not in the
released compiler yet). They are published on the public fork
[jasontally/blood](https://github.com/jasontally/blood), branch
`pureblooded-target` (based on Blood v0.0.26). Build it with a bootstrap Blood
compiler and seal its std store:

```sh
git clone https://github.com/jasontally/blood.git
cd blood
git checkout pureblooded-target
blood build --dev blood.drive.main -o /path/to/blood-dev
/path/to/blood-dev build --std-store /path/to/stdstore
```

Then run the same commands with that compiler and
`BLOOD_STD_STORE=/path/to/stdstore`.

## Reference

- ESP-IDF bundled FreeRTOS kernel:
  [espressif/esp-idf FreeRTOS-Kernel](https://github.com/espressif/esp-idf/tree/master/components/freertos/FreeRTOS-Kernel)
- ESP-IDF FreeRTOS wrapper and test apps:
  [espressif/esp-idf components/freertos](https://github.com/espressif/esp-idf/tree/master/components/freertos)
- Blood language and compiler:
  [anomalyco/blood](https://github.com/anomalyco/blood) and the
  [Blood skill](https://github.com/anomalyco/blood/blob/dev/skills/blood/SKILL.md)

## Stack layers

![PureBlooded stack layers](assets/stack.svg)

Applications are at the top and silicon is at the bottom. Arrows point to dependencies; peers share a row. The full table is in [docs/stack.md](docs/stack.md) in PureBloodedPlatform.

```text
L6 APPLICATIONS
  blood-esp32-demo (ESP32-S3, RTOS)   PureBloodedDeviceVerify (ESP32-C6, no kernel)   PureBloodedAdaptiveDemo (ESP32-C6, no kernel)

L5 BOARD SUPPORT + KERNEL (peers; BSP and RTOS do not depend on each other)
  PureBloodedBSP: bsp -> Platform drivers; components tca9554/cst816/st77916/es8311;
                  boards waveshare_esp32s3_touch_lcd_1_85c + waveshare_esp32c6_touch_amoled_1_8
  PureBloodedRTOS: kernel + host sim, ESP32-S3 and ESP32-C6 ports;
                   no Platform package deps; used by ESP32-S3 apps only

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

- Applications depend on their board package, matching live layers, and Platform packages. Only `blood-esp32-demo` depends on PureBloodedRTOS today; `PureBloodedDeviceVerify` and `PureBloodedAdaptiveDemo` do not.
- `bsp` depends only on Platform `drivers`. The C6 board package composes the `esp32c6` live layer directly. The S3 board package receives its live layers from the application at its root.
- PureBloodedPlatform does not depend on PureBloodedRTOS. `soc` is the root. `runtime` and `boot` depend on `soc`; `drivers` adds `runtime`; live layers add `boot` (and `drivers` on C6).
- The build foundation is the Blood compiler fork: `pureblooded-target` adds the `esp32s3` target, and `riscv-port` adds `riscv32imac` and `riscv32imafc`.
