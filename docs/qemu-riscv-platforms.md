# QEMU RISC-V RTOS platform ranking and status

Every RISC-V machine listed by QEMU 11.2 (`qemu-system-riscv64` and `qemu-system-riscv32`;
non-RISC-V `boston-aia` and `amd-microblaze-v-generic` excluded), ranked by (1) completeness and
stability of the QEMU model and (2) FreeRTOS/pure-Blood usage and relevance. Work proceeds one
platform at a time; each must pass the RTOS probe plus platform-specific stress and the
PureBloodedRTOS host gates.

| Rank | Machine | QEMU model completeness | FreeRTOS popularity | Status / plan |
| --- | --- | --- | --- | --- |
| 1 | `virt` RV64 (incl. `rva23u64`/`rva23s64`) | First-class, most complete: CLINT/PLIC, SMP, NS16550, VirtIO/PCI, many CPU models | Highest for QEMU-based RV64 FreeRTOS demos and CI | **Done**: single-hart 22-check probe (incl. PLIC IRQ, RVV vlen 128/256/512, rva23u64) and 2-hart SMP 5-check probe; `riscv64imac`/`imafdc`/`imafdcv` |
| 2 | `virt` RV32 | Same first-class virt platform | Very high: widest embedded RISC-V FreeRTOS deployment (RV32IMAC/IMAFC) | **Done**: 22-check probe passes on `riscv32imac` and `riscv32imafc` via `std.port.select_machine(.QemuVirt)` (CLINT tick, PLIC claim/complete, UART THRE IRQ); see `apps/QemuRiscv32Probe/` |
| 3 | `sifive_u` (RV64 U54/U74) | First-class SiFive U series: CLINT, PLIC, UART, GEM, SMP | High: classic HiFive Unleashed-class FreeRTOS target | **Done**: `riscv64imac` single-hart 22/22 (SiFive UART0, PLIC source 4, 1 MHz CLINT, `rtosprobe` via `.SifiveU`) and 2-hart SMP 5/5; see `apps/QemuSifiveUProbe/`, `apps/QemuSifiveUSmpProbe/` |
| 4 | `sifive_e` (RV32 E31) | First-class SiFive E series MCU model: CLINT, PLIC, UART, GPIO | High: HiFive1-class embedded FreeRTOS target | **Done**: `riscv32imac` 10-check probe 10/10 (XIP `0x20400000` + 16 KiB DTIM `0x80000000`, SiFive UART0 `0x10013000`, PLIC source 3, 32.768 kHz CLINT, 1024 Hz tick, ISR-driven blocking wakeups) via `.SifiveE`; see `apps/QemuSifiveEProbe/` |
| 5 | `microchip-icicle-kit` (PolarFire RV64GC, 4 harts) | Moderate: core CLINT/PLIC/UART/MMU present, many SoC peripherals absent | Medium: PolarFire SoC FreeRTOS demo exists | **Done**: `riscv64imac` 22-check probe 22/22 (boot hart 0 E51, hart 1 parked, `-bios none -kernel`, 1 MHz CLINT, MMUART0 `0x20000000` 16550 stride 4, PLIC source 90 via `std.port` 192-source RV64 IRQ slots, ISR wakeups) via `.MicrochipIcicle`; see `apps/QemuMicrochipIcicleProbe/` |
| 6 | `spike` | First-class ISA/HTIF reference platform, minimal devices | Medium in RISC-V toolchains, low for FreeRTOS | **Done**: `riscv64imac` 21-check probe 21/21 (CLINT 10 MHz, HTIF console/exit via weak `tohost`/`fromhost` symbols and `.tohost` at `0x80080000`; PLIC IRQ check skipped because spike has no PLIC); see `apps/QemuSpikeProbe/` |
| 7 | `opentitan` (RV32IMC Ibex, Earl Grey) | First-class QEMU OpenTitan model | Low-medium (security MCU demos) | **Done**: `riscv32imac` 22-check probe 22/22 (flash `0x20000400` + 128 KiB SRAM `0x10000000`, ibex-uart `0x40000000`, PLIC `0x48000000` source 1, ibex-timer `0x40100000` at 10 kHz, no-A lock path) via `.Opentitan`; see `apps/QemuOpentitanProbe/` |
| 8 | `k230` (Kendryte K230) | Newer machine, partial SoC peripherals | Low for FreeRTOS | **Done**: `riscv64imafdc` 22-check probe 22/22 (boot ROM `0x08000000`, ELF via `-bios` in M-mode, ns16550 UART0 `0x91400000` stride 4, PLIC `0xF00000000` source 16, ACLINT `0xF04000000` 10 MHz) via `.K230`; see `apps/QemuK230Probe/` |
| 9 | `milkv-duo` (CV1800B C906) | Partial SoC model, limited devices | Low | **Done**: `riscv64imafdc` 22-check probe 22/22 (64 MiB RAM `0x80000000`, DesignWare UART0 `0x04140000` stride 4, PLIC `0x70000000` source 44, ACLINT `0x74000000` 10 MHz, `-bios none -kernel`) via `.MilkvDuo`; see `apps/QemuMilkvDuoProbe/` |
| 10 | `riscv-server-ref` | Complete server-class reference but SBI/OpenSBI-oriented, no M-mode bare-metal path | Low for FreeRTOS | **Done**: `riscv64imafdc` 21-check probe 21/21 (ACLINT mtimer `0x02000000` mtimecmp `+0` / mtime `+0x7FF8`, NS16550 `0x10000000` byte registers, no PLIC so IRQ check skipped) via `.RiscvServerRef`; see `apps/QemuRiscvServerRefProbe/` |
| 11 | `tt-atlantis` / `xiangshan-kunminghu` | Experimental/niche SoC models | Very low | **Done**: `tt-atlantis` `riscv64imafdc` 21-check probe 21/21 (boot at `0x0` via `-bios -smp 1`, ACLINT `0xa2180000` mtime `+0` / mtimecmp `+0x8000` at 1 GHz, UART1 `0xd4110000` stride 4; no PLIC) and `xiangshan-kunminghu` `riscv64imafdc` 21-check probe 21/21 (boot at `0x80000000` via `-bios`, ACLINT `0x38000000` at 1 MHz, serial `0x310b0000` stride 4; no PLIC); see `apps/QemuTtAtlantisProbe/`, `apps/QemuXiangshanKunminghuProbe/` |
| 12 | `shakti_c` (deprecated in QEMU) | Deprecated/unmaintained in QEMU with no known users | Very low | **Not planned** |

Current verified QEMU commands and probe expectations are in each probe's README:
`apps/QemuRiscv64Probe/`, `apps/QemuRiscv64SmpProbe/`, `apps/QemuRiscv32Probe/`,
`apps/QemuSifiveUProbe/`, `apps/QemuSifiveUSmpProbe/`, `apps/QemuSifiveEProbe/`,
`apps/QemuMicrochipIcicleProbe/`, `apps/QemuSpikeProbe/`, `apps/QemuOpentitanProbe/`, `apps/QemuK230Probe/`, `apps/QemuMilkvDuoProbe/`,
`apps/QemuRiscvServerRefProbe/`, `apps/QemuTtAtlantisProbe/`, and
`apps/QemuXiangshanKunminghuProbe/`. Platform expansion stops after rank 11; `shakti_c` is
recorded as not planned because QEMU marks the machine deprecated and unmaintained.
