# PureBloodedRTOS

A pure-Blood embedded stack: the FreeRTOS-compatible kernel, platform packages, chip support, board support, and applications in one Blood workspace.

This repository is the monorepo for the PureBlooded components. The Blood compiler target work lives in the [jasontally/blood](https://github.com/jasontally/blood) fork (`pureblooded-target` for ESP32-S3, `riscv-port` for ESP32-C6, `riscv64-port-v0.0.29` for QEMU RISC-V).

> **Pre-alpha warning:** Like upstream [Blood](https://github.com/anomalyco/blood), PureBloodedRTOS is pre-alpha software under active development. This project tracks Blood closely and will rebase onto newer Blood versions frequently. Expect breaking changes between rebases, including ABI or interface changes, especially when Blood begins providing a standard-library or first-party package that replaces something implemented here. Pin exact revisions (the workspace toolchain version in `workspace.blood` and `package.lock`) for reproducible builds and expect to port code when rebasing.

## Releases

Prebuilt flash images are attached to GitHub releases:
[PureBloodedRTOS releases](https://github.com/jasontally/PureBloodedRTOS/releases).

Release stage gates — including the `tear` fuzz campaign required before beta
and production releases — are defined in [docs/releasing.md](docs/releasing.md).

Current pre-release: [`c6-alpha-20270101`](https://github.com/jasontally/PureBloodedRTOS/releases/tag/c6-alpha-20270101)
contains:

| Image | Board | Notes |
| --- | --- | --- |
| `adaptivedemo.bin` | ESP32-C6 Touch-AMOLED-1.8 | Ichor Skimmer / Crimson Synth adaptive demo, silent by default |
| `deviceverify.bin` | ESP32-C6 Touch-AMOLED-1.8 | DeviceVerify UART image |
| `blooddemo-s3.bin` | ESP32-S3 Touch-LCD-1.85C V2 | Blood demo / Ichor Skimmer / Crimson Synth, silent by default |
| `deviceverify-s3.bin` | ESP32-S3 Touch-LCD-1.85C V2 | DeviceVerify baseline: display, touch, mic, MP3 tone, PSRAM, RTC, battery, ULP-RISC-V, UART; Wi-Fi/BLE checks not yet ported |

ESP32-S3 DeviceVerify Wi-Fi and BLE checks are not yet ported; display, touch, microphone, MP3 tone, PSRAM, RTC, battery, and ULP-RISC-V checks are hardware-validated.

## See it running

Two physical boards side by side — ESP32-S3 Touch-LCD-1.85C V2 (left, round
360×360) and ESP32-C6 Touch-AMOLED-1.8 (right, 368×448) — recorded from the
camera, perspective-corrected to straight-on views, masked to the devices, and
driven by touch injection over USB-Serial/JTAG (the dark circles mark touches).

**Blood demo** — Ichor Skimmer / Crimson Synth on both boards:

![Blood demo on ESP32-S3 and ESP32-C6](assets/blood-demo-s3-c6.gif)

Taps above the waterline drop drips, taps below create ripples, drags stir the
pool, and a stationary long press starts Ichor Skimmer on both boards. An
ambient hint (`HIDDEN GAME: HOLD TO PLAY`) advertises the hidden game. The game
runs on elapsed time rather than frame count, and low-power devices such as the
C6 render the 1:1 360×360 canvas with reduced sky/water detail (no per-pixel
scaling, static rows skipped), cutting its frame time by roughly a third.

**DeviceVerify** — the hardware verification image on both boards:

![DeviceVerify on ESP32-S3 and ESP32-C6](assets/deviceverify-s3-c6.gif)

The clip walks through microphone capture, the synthetic touch check, the
5-point registration test, the C6 Wi-Fi setup and BLE pairing screens, and the
motion check (live IMU on C6; no IMU present on S3).

### What DeviceVerify is, and why we keep it

`PureBloodedDeviceVerify` (C6) and `PureBloodedDeviceVerifyS3` (S3 baseline) are
the stack's pure-Blood hardware verification images. Each boots a board and
exercises its hardware through the same driver, BSP, runtime, and RTOS layers
the demos use: display and touch, synthetic and manual 5-point touch
registration, microphone capture, the frequency-sweep tone, RTC and battery, and
the chip-specific features (PSRAM and ULP-RISC-V on S3; Wi-Fi, BLE pairing,
802.15.4/Thread bring-up, PMIC, LP core, and live IMU readings on C6).
It exists because board bring-up, compiler rebases, and stack changes need one
repeatable "is this board healthy?" check that is independent of any one demo
and does not need a person to drive it: the same image accepts UART commands
(`P <x> <y>` tap, `T <x> <y> <down>` press/release, `S` status, `H` help,
`C <ssid> <password>` Wi-Fi connect), which is how the GIF above was recorded
and how latency and touch-to-response numbers are measured. Where a path is not
ported yet (S3 radio, S3 IMU) report `ok=0` with a backend tag (`backend=missing` or `backend=absent-imu`).

On QEMU RISC-V targets, `QemuDeviceVerify` (virt RV64/RV32) and
`QemuSifiveUDeviceVerify` (sifive_u RV64), and `QemuShaktiCDeviceVerify`
(shakti_c RV64, UART-only) run the same RTOS tick and pure network-codec
self-tests plus wired-Ethernet DHCP/ARP/ICMP/DNS/TCP/HTTP checks over UART, and
report `display=0 touch=0 audio=0 mic=0 wifi=0 ble=0` because QEMU models no
panel, touch, audio, Wi-Fi, or BLE hardware. `QemuBloodDemo` (virt
RV64/RV32), `QemuSifiveUBloodDemo` (sifive_u RV64), and `QemuShaktiCBloodDemo`
(shakti_c RV64) run the shared `blooddemocore` demo in an ANSI truecolor
half-block terminal renderer over UART, with `T`/`P` touch injection. Wired
Ethernet uses virtio-net over legacy virtio-mmio on `virt` and the built-in
Cadence GEM on `sifive_u`; shakti_c has no modelled wired NIC.

## Packages

| Path | Package(s) | What it does |
| --- | --- | --- |
| `rtos/` | `purebloodedrtos` | FreeRTOS-compatible kernel, shared port, ESP32-S3 and ESP32-C6 ports, and QEMU RISC-V support through `std.port` |
| `platform/soc/` | `soc` | SoC memory map, clocks, cache/PSRAM, interrupt controller, raw peripheral primitives |
| `platform/runtime/` | `runtime` | startup, heap/PSRAM, panic, TLS/atomics, IRQ dispatch, clock/tick, capability-checked fixed memory, std adapters |
| `platform/drivers/` | `drivers` | Driver service interfaces and ESP32-S3 implementations: GPIO, I2C, SPI, LCD, I2S, LEDC, ADC, timers, USB-Serial/JTAG |
| `platform/boot/` | `boot` | Second-stage bootloader, flash/partition/image format and loading, recovery |
| `platform/net/` | `net` | Pure network protocol codecs (Ethernet/ARP, IPv4/IPv6, ICMP, UDP, TCP, DHCPv4/v6, DNS, AES-CCM/CCMP, 6LoWPAN), `net.Nic` seam, and wired-Ethernet verification |
| `platform/radio/` | `radio` | Shared analog-I2C PHY primitives, BLE PHY helpers, and radio time-slicing scheduler |
| `platform/audio/` | `audio` | Pure-Blood MP3 decode, PCM frame assembly, and audio tables |
| `chips/esp32s3/` | `esp32s3` | ESP32-S3 live bindings: MMIO, CPU, time, console, interrupts, flash, boot target, PSRAM, startup |
| `chips/esp32c6/` | `esp32c6` | ESP32-C6 live bindings: MMIO, console, GPIO/I2C/SPI/I2S/GDMA, SYSTIMER, CO5300 AMOLED, CST820 touch, AXP2101 PMIC, PHY/RF/BLE |
| `chips/qemu/` | `qemu` | QEMU RISC-V live MMIO/time/console, UART RX/TX, seeded random, and wired Ethernet NICs (virtio-net legacy on `virt`, Cadence GEM on `sifive_u`) |
| `bsp/` | `bsp`, `components/*`, `boards/*` | Generic board services, reusable device components, board packages (round 360×360 ESP32-S3 LCD, tall 368×448 ESP32-C6 AMOLED) |
| `apps/blood-esp32-demo/` | `blooddemo`, `blooddemocore` | ESP32-S3 board/wiring entry and shared demo core (fit, scaling, touch/UI, silent volume 0): Crimson Eclipse, Crimson Synth, Ichor Skimmer |
| `apps/PureBloodedDeviceVerify/` | `purebloodeddeviceverify` | Shared hardware verification UI, checks, and UART parser for DeviceVerify images |
| `apps/PureBloodedDeviceVerifyS3/` | `purebloodeddeviceverifys3` | ESP32-S3 DeviceVerify baseline (display/touch/audio/PSRAM/RTC/battery/ULP-RISC-V/UART; Wi-Fi/BLE not yet ported) |
| `apps/PureBloodedAdaptiveDemo/` | `purebloodedadaptivedemo` | ESP32-C6 board/wiring entry for the shared adaptive demo over 368×448 |
| `apps/QemuDeviceVerifyKit/`, `apps/QemuDeviceVerify/`, `apps/QemuSifiveUDeviceVerify/`, `apps/QemuShaktiCDeviceVerify/` | `qemudeviceverifykit`, `qemudeviceverify`, `qemusifiveudeviceverify`, `qemushakticdeviceverify` | QEMU RISC-V DeviceVerify over UART with wired-Ethernet checks (virt/sifive_u) |
| `apps/QemuDemoKit/`, `apps/QemuBloodDemo/`, `apps/QemuSifiveUBloodDemo/`, `apps/QemuShaktiCBloodDemo/` | `qemudemo`, `qemublooddemo`, `qemusifiveublooddemo`, `qemushakticblooddemo` | QEMU RISC-V Blood demo over UART terminal rendering with touch injection |

Component READMEs live beside their packages.

## Stack layers

![PureBloodedRTOS package dependencies](assets/stack.svg)

The stack above is ordered from applications to silicon using the workspace `package.blood` dependencies. The exact direct-edge list is in [docs/stack.md](docs/stack.md).

```text
APPS
  Demo entries (S3 blooddemo + C6 purebloodedadaptivedemo)
    -> blooddemocore, S3 board, C6 board, bsp, drivers, runtime, soc, boot,
       esp32s3, esp32c6, purebloodedrtos
  PureBloodedDeviceVerify
    -> purebloodedrtos, bsp, C6 board, esp32c6, drivers, runtime, soc, net, flac
  QemuDeviceVerify / QemuSifiveUDeviceVerify / QemuShaktiCDeviceVerify
    -> qemudeviceverifykit -> purebloodedrtos, qemu -> soc, runtime, net
  QemuBloodDemo / QemuSifiveUBloodDemo / QemuShaktiCBloodDemo
    -> qemudemo -> purebloodedrtos, blooddemocore, qemu -> soc, runtime, net

BOARDS
  waveshare_esp32s3_touch_lcd_1_85c -> bsp, tca9554, cst816, st77916, es8311, es7210, drivers, runtime (test: soc)
  waveshare_esp32c6_touch_amoled_1_8 -> bsp, tca9554, es8311, esp32c6, drivers, runtime, soc

BSP / COMPONENTS
  bsp -> drivers
  tca9554, st77916, es8311 -> drivers, runtime
  cst816 -> bsp, drivers

CHIPS
  esp32s3, esp32c6 -> soc, runtime, boot, drivers, radio
  qemu -> soc, runtime, net

PLATFORM
  drivers -> soc, runtime
  runtime, boot -> soc
  radio -> soc
  net, audio -> no package dependencies

KERNEL / SHARED
  purebloodedrtos -> no package dependencies
  blooddemocore -> no package dependencies
  flac -> external Blood package (package.lock)

BUILD FOUNDATION (separate fork: jasontally/blood)
  pureblooded-target (esp32s3) · riscv-port (riscv32imac/riscv32imafc) · riscv64-port-v0.0.29 (riscv64imac/riscv64imafdc/riscv64imafdcv)
  std.hw · std.target · std.port · @section
```

- Applications depend on `purebloodedrtos`, a board package, a chip package, and Platform packages. Platform and chip packages do not depend on `rtos`.
- `bsp` depends only on `drivers`. Components add `runtime` where needed. The C6 board composes `esp32c6`; the S3 board receives `esp32s3` from the app at its root.
- `net` is a standalone protocol package with no package dependencies; `PureBloodedDeviceVerify` and `chips/qemu` consume it. The `net.Nic` service is implemented by `qemu.Ethernet` for QEMU virtio-net and Cadence GEM. `audio` is a standalone MP3/PCM package consumed by `PureBloodedDeviceVerify` and `PureBloodedDeviceVerifyS3`; `radio` holds shared PHY helpers over `soc`.
- `blood-esp32-demo` (S3) and `PureBloodedAdaptiveDemo` (C6) are thin board/wiring entries over the shared `blooddemocore` package (blooddemocore). `PureBloodedDeviceVerify` and `PureBloodedDeviceVerifyS3` remain separate images.

## Build and test

This is a Blood workspace (`workspace.blood`, toolchain `0.0.29`). From the repository root:

```sh
blood check
blood lint
blood test
```

Host tests use fake MMIO and service layers and need no hardware. Device builds need the fork compiler and sealed std store described in [platform/README.md](platform/README.md).

## Hardware and emulated platforms

Verified boards:

- Waveshare ESP32-S3-Touch-LCD-1.85C with ESP32-S3 (dual-core Xtensa LX7).
- Waveshare ESP32-C6-Touch-AMOLED-1.8 (V2) with ESP32-C6 (single-core RISC-V RV32IMAC).

QEMU-verified RISC-V RTOS platforms (see [docs/qemu-riscv-platforms.md](docs/qemu-riscv-platforms.md)
for the ranked roadmap and exact probe commands):

| Machine | ISA / target | Probe | Notes |
| --- | --- | --- | --- |
| `qemu-system-riscv64 -M virt` | `riscv64imafdc` / `riscv64imafdcv` | 22-check single-hart, 5-check 2-hart SMP | RVV 1.0 (vlen 128/256/512, `rva23u64`), PLIC IRQ, per-hart CLINT tick, MSIP cross-core; UART DeviceVerify/Demo; virtio-net wired Ethernet |
| `qemu-system-riscv32 -M virt` | `riscv32imac` / `riscv32imafc` | 22-check single-hart | CLINT tick, PLIC claim/complete, UART0 THRE IRQ; UART DeviceVerify/Demo; virtio-net wired Ethernet |
| `qemu-system-riscv64 -M sifive_u` | `riscv64imac` | 22-check single-hart, 5-check 2-hart SMP | SiFive UART0, PLIC source 4, 1 MHz CLINT; UART DeviceVerify/Demo; built-in GEM wired Ethernet |
| `qemu-system-riscv32 -M sifive_e` | `riscv32imac` | 10-check compact | XIP flash + 16 KiB DTIM, SiFive UART0 `0x10013000`, PLIC source 3, 32.768 kHz CLINT at 1024 Hz |
| `qemu-system-riscv64 -M microchip-icicle-kit` | `riscv64imac` | 22-check single-hart | Boot hart 0 E51, MMUART0 `0x20000000` (16550 stride 4), PLIC source 90, 1 MHz CLINT |
| `qemu-system-riscv64 -M spike` | `riscv64imac` | 21-check single-hart | CLINT 10 MHz, HTIF console/exit; no PLIC (IRQ check skipped) |
| `qemu-system-riscv32 -M opentitan` | `riscv32imac` | 22-check single-hart | Flash `0x20000400` + 128 KiB SRAM, ibex-uart `0x40000000`, PLIC `0x48000000` source 1, ibex-timer `0x40100000` 10 kHz |
| `qemu-system-riscv64 -M k230` | `riscv64imafdc` | 22-check single-hart | ELF via `-bios` at boot ROM target `0x08000000` (M-mode, no OpenSBI/DTB), ns16550 UART0 `0x91400000`, PLIC `0xF00000000` source 16, ACLINT `0xF04000000` 10 MHz |
| `qemu-system-riscv64 -M milkv-duo` | `riscv64imafdc` | 22-check single-hart | 64 MiB RAM `0x80000000`, DesignWare UART0 `0x04140000` stride 4, PLIC `0x70000000` source 44, ACLINT `0x74000000` 10 MHz |
| `qemu-system-riscv64 -M riscv-server-ref` | `riscv64imafdc` | 21-check single-hart | ACLINT mtimer `0x02000000` (mtimecmp `+0`, mtime `+0x7FF8`), NS16550 `0x10000000`; no PLIC (IRQ check skipped) |
| `qemu-system-riscv64 -M tt-atlantis` | `riscv64imafdc` | 21-check single-hart | Boot at `0x0` via `-bios -smp 1`, ACLINT `0xa2180000` (mtime `+0`, mtimecmp `+0x8000`, 1 GHz), UART1 `0xd4110000` stride 4; no PLIC |
| `qemu-system-riscv64 -M xiangshan-kunminghu` | `riscv64imafdc` | 21-check single-hart | Boot at `0x80000000` via `-bios`, ACLINT `0x38000000` (1 MHz), serial `0x310b0000` stride 4; no PLIC |
| `qemu-system-riscv64 -M shakti_c` | `riscv64imac` | 21-check single-hart | QEMU marks deprecated; `-bios` ELF at `0x80000000`, Shakti UART `0x00011300`, ACLINT `0x02000000` 10 MHz, PLIC no wired source (IRQ check skipped); UART DeviceVerify/Demo |

Probes live under `apps/Qemu*Probe/` and share the console/task-check logic in
`apps/QemuRiscvProbeKit/`. QEMU machine console/UART, timer, and wired-NIC code
lives in `chips/qemu/`; `QemuDeviceVerify`/`QemuSifiveUDeviceVerify`/`QemuShaktiCDeviceVerify` and
`QemuBloodDemo`/`QemuSifiveUBloodDemo`/`QemuShaktiCBloodDemo` are documented in
their app READMEs. QEMU targets have UARTs and, on `virt`/`sifive_u`, wired
Ethernet; they do not model a display, touch controller, audio codec, Wi-Fi,
or BLE.

## License

[MIT](LICENSE)
