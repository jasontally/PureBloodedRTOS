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
- **QEMU verified:** `qemu-system-riscv64 -M virt` with `riscv64imafdc` /
  `riscv64imafdcv` (RVV 1.0, vlen 128/256/512, `rva23u64`): the 22-check
  single-hart probe passes (including PLIC external interrupt and vector
  context switch) and the 5-check 2-hart SMP probe passes (per-hart CLINT
  tick, CLINT MSIP cross-core yields, per-hart PLIC contexts, secondary-hart
  startup). `qemu-system-riscv32 -M virt` with `riscv32imac` / `riscv32imafc`
  passes the 22-check probe through `std.port.select_machine(.QemuVirt)`.
- **QEMU verified (sifive_u):** `qemu-system-riscv64 -M sifive_u` with
  `riscv64imac` (`sifive-u54` CPU): 22-check single-hart probe (SiFive UART0,
  PLIC source 4, 1 MHz CLINT) and 5-check 2-hart SMP probe pass via
  `std.port.select_machine(.SifiveU)`.
- **QEMU verified (sifive_e):** `qemu-system-riscv32 -M sifive_e` with
  `riscv32imac` (`sifive-e31` CPU, XIP flash `0x20400000`, 16 KiB DTIM):
  compact 10-check probe passes (SiFive UART0 `0x10013000`, PLIC source 3,
  32.768 kHz CLINT at 1024 Hz, tick-hook ISR wakeups) via
  `std.port.select_machine(.SifiveE)`.
- **QEMU verified (microchip-icicle-kit):** `qemu-system-riscv64 -M microchip-icicle-kit`
  with `riscv64imac` (`-bios none -kernel`; boot hart 0 E51, hart 1 parked by the
  runtime): 22-check probe passes (MMUART0 `0x20000000` 16550 with 4-byte register
  stride, PLIC source 90, 1 MHz CLINT) via `std.port.select_machine(.MicrochipIcicle)`.
- **QEMU verified (spike):** `qemu-system-riscv64 -M spike` with `riscv64imac` and a
  `.tohost` linker script: 21-check probe passes (CLINT 10 MHz, HTIF console and exit via
  the runtime's weak `tohost`/`fromhost` symbols; PLIC IRQ check skipped because spike has
  no PLIC) via `std.port.select_machine(.Spike)`.
- **QEMU verified (opentitan):** `qemu-system-riscv32 -M opentitan` with `riscv32imac`
  and `opentitan.ld` (flash `0x20000400`, 128 KiB SRAM `0x10000000`): 22-check probe
  passes (ibex-uart `0x40000000`, PLIC `0x48000000` source 1, ibex-timer `0x40100000`
  at 10 kHz; no-A lock path for QEMU's Ibex core) via
  `std.port.select_machine(.Opentitan)`.
- **QEMU verified (k230):** `qemu-system-riscv64 -M k230` with `riscv64imafdc` and
  `k230.ld` (ELF loaded via `-bios` at `0x08000000`, M-mode): 22-check probe passes
  (ns16550 UART0 `0x91400000` stride 4, PLIC `0xF00000000` source 16, ACLINT
  `0xF04000000` 10 MHz) via `std.port.select_machine(.K230)`.
- **QEMU verified (milkv-duo):** `qemu-system-riscv64 -M milkv-duo` with `riscv64imafdc`
  and `milkv_duo.ld` (64 MiB RAM at `0x80000000`, `-bios none -kernel`): 22-check probe
  passes (DesignWare UART0 `0x04140000` stride 4, PLIC `0x70000000` source 44, ACLINT
  `0x74000000` 10 MHz) via `std.port.select_machine(.MilkvDuo)`.
- **QEMU verified (riscv-server-ref):** `qemu-system-riscv64 -M riscv-server-ref` with
  `riscv64imafdc` (default 128 MiB linker script, `-bios none -kernel`): 21-check probe
  passes (ACLINT mtimer `0x02000000` at 10 MHz, NS16550 `0x10000000` byte registers; the
  PLIC IRQ check is skipped because the machine has no PLIC) via
  `std.port.select_machine(.RiscvServerRef)`.
- **QEMU verified (tt-atlantis / xiangshan-kunminghu):** `tt-atlantis` with
  `riscv64imafdc`, `tt_atlantis.ld`, `-smp 1 -bios <elf>` (boot at `0x0`, ACLINT
  `0xa2180000` mtime `+0`/mtimecmp `+0x8000` at 1 GHz, UART1 `0xd4110000` stride 4) and
  `xiangshan-kunminghu` with `riscv64imafdc`, default 128 MiB script, `-bios <elf>`
  (ACLINT `0x38000000` at 1 MHz, serial `0x310b0000` stride 4) each pass the 21-check
  probe (PLIC check skipped; both machines have no PLIC) via
  `std.port.select_machine(.TtAtlantis)` / `(.XiangshanKunminghu)`.
  See `apps/QemuRiscv64Probe/`, `apps/QemuRiscv64SmpProbe/`,
  `apps/QemuRiscv32Probe/`, `apps/QemuSifiveUProbe/`,
  `apps/QemuSifiveUSmpProbe/`, `apps/QemuSifiveEProbe/`,
  `apps/QemuMicrochipIcicleProbe/`, `apps/QemuSpikeProbe/`,
  `apps/QemuOpentitanProbe/`, `apps/QemuK230Probe/`, `apps/QemuMilkvDuoProbe/`,
  `apps/QemuRiscvServerRefProbe/`, `apps/QemuTtAtlantisProbe/`,
  `apps/QemuXiangshanKunminghuProbe/`, `apps/QemuShaktiCProbe/`, and
  `../docs/qemu-riscv-platforms.md`.
- **QEMU verified (shakti_c):** `qemu-system-riscv64 -M shakti_c` with
  `riscv64imac` and `-bios <elf>`: 21-check probe passes (boot at `0x80000000`
  via ROM `0x1000`, Shakti UART `0x00011300`, ACLINT `0x02000000` at 10 MHz,
  PLIC `0x0c000000` with no wired source so the PLIC IRQ check is skipped) via
  `std.port.select_machine(.ShaktiC)`. QEMU marks `shakti_c` deprecated and
  unmaintained, and it has no wired NIC model.
  QEMU `virt` (RV64/RV32), `sifive_u` (RV64), and `shakti_c` (RV64 UART-only)
  also run UART DeviceVerify images (`apps/QemuDeviceVerify/`,
  `apps/QemuSifiveUDeviceVerify/`, `apps/QemuShaktiCDeviceVerify/`) with wired
  Ethernet checks over virtio-net legacy virtio-mmio or Cadence GEM on
  virt/sifive_u, and UART Blood demo entries (`apps/QemuBloodDemo/`,
  `apps/QemuSifiveUBloodDemo/`, `apps/QemuShaktiCBloodDemo/`).
- Kernel tests run on the host. On ESP32-S3, the port, SMP scheduling, tick,
  interrupts, queues, notifications, timers, and context switching are
  verified on hardware. On ESP32-C6, the direct-switch port with the
  SYSTIMER/PLIC interrupt tick passed a 20-check hardware probe: startup,
  yield and context switch, preemptive time slicing, queues, task
  notifications, event groups, stream/message buffers, software timers,
  critical sections, and a 180 s smoke run at 1000 Hz.
  [Probe evidence](../chips/esp32c6/docs/reviews/c6-rtos-probe.md).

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
| PureBloodedRTOS | [jasontally/PureBloodedRTOS](https://github.com/jasontally/PureBloodedRTOS) | Pure-Blood kernel (tasks, scheduler, queues, timers, synchronization), ESP32-S3/C6 ports, and QEMU RISC-V support |
| PureBloodedPlatform | [jasontally/PureBloodedPlatform](https://github.com/jasontally/PureBloodedRTOS/tree/main/platform) | `soc` (registers/memory map), `runtime` (startup, console, time, heap, panic, interrupts), `drivers`, `boot`, `net`, `radio`, and `audio` |
| PureBloodedESP32S3 | [jasontally/PureBloodedESP32S3](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32s3) | Live ESP32-S3 layers for `soc.Mmio`, `runtime.Cpu`/`Time`/`Console`, interrupts, `boot.Flash`, and `boot.BootTarget` |
| PureBloodedESP32C6 | [jasontally/PureBloodedESP32C6](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32c6) | Live ESP32-C6 layers for MMIO, console, GPIO/I2C/SPI/I2S/GDMA, SYSTIMER, CO5300, CST820, AXP2101, PHY/RF/BLE |
| PureBloodedBSP | [jasontally/PureBloodedBSP](https://github.com/jasontally/PureBloodedRTOS/tree/main/bsp) | Generic board services, reusable device components, and the Waveshare ESP32-S3-Touch-LCD-1.85C board package |
| blood-esp32-demo | [jasontally/blood-esp32-demo](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/blood-esp32-demo) | Complete application example and game using the full PureBlooded stack on ESP32-S3 |

PureBloodedRTOS is an optional kernel layer above the compiler port primitives. Applications such as `blood-esp32-demo`, `PureBloodedDeviceVerify`, `PureBloodedAdaptiveDemo`, and the QEMU demo/verify entries depend on it; platform and chip packages never depend on the RTOS kernel. See [Stack layers](../README.md#stack-layers) in the root README for the layer map and dependency rules.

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
[jasontally/blood](https://github.com/jasontally/blood): branch
`pureblooded-target` for ESP32-S3 (based on Blood v0.0.29), branch
`riscv-port` for ESP32-C6, and branch `riscv64-port-v0.0.29` for QEMU RISC-V.
Build the matching branch with a bootstrap Blood compiler and seal its std
store:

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

See [Stack layers](../README.md#stack-layers) in the root README for the diagram, layer map, and dependency table.
