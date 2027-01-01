# QEMU tt-atlantis (RV64 Ascalon-X) RTOS probe

Runs the shared PureBloodedRTOS probe on QEMU `tt-atlantis` using `riscv64imafdc`.
The Atlantis boot ROM at `0x80000000` jumps to the firmware load address `0x0`; DDR low
aliases the first 2 GiB of RAM at `0x0`. `tt_atlantis.ld` places code/data/bss/heap and a
64 KiB stack in the first 128 MiB, and the ELF is supplied as `-bios`. Use `-smp 1` so only
one Ascalon hart starts (extra harts would park in the runtime).

`std.port.select_machine(.TtAtlantis)` selects the machine:

- Console: DesignWare UART1 at `0xd4110000` with 4-byte register stride (THR `+0`,
  LCR `+0x0C`, LSR `+0x14`, IER `+4`); this is serial interface 0 for the Ascalon console.
- Tick: ACLINT mtimer at `0xa2180000` with mtime `+0` and mtimecmp `+0x8000` at 1 GHz;
  1000 Hz = 1,000,000 ticks per period.
- Interrupts: no PLIC (AIA APLIC/IMSIC instead), so the PLIC external-interrupt check is
  skipped and printed as `SKIP PLIC external interrupt (no PLIC on QEMU tt-atlantis)`.

The probe runs 21 checks and halts in `wfi`; run it with a timeout and check the summary.

```sh
blood build --target riscv64imafdc --linker-script apps/QemuTtAtlantisProbe/tt_atlantis.ld \
    apps/QemuTtAtlantisProbe -o /tmp/qemu-tt-atlantis.elf
timeout 25 qemu-system-riscv64 -M tt-atlantis -smp 1 -bios /tmp/qemu-tt-atlantis.elf -nographic
```

Expected output ends with `RTOS_RV64_SUMMARY PASS=21 FAIL=0 TICK_HZ=1000`.
