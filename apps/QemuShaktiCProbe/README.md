# QEMU shakti_c (RV64) RTOS probe

Runs the shared PureBloodedRTOS probe on QEMU `shakti_c` using `riscv64imac`
(soft-float; QEMU's `shakti-c` CPU inherits the `sifive-u` model). QEMU marks
`shakti_c` deprecated and unmaintained; the machine still loads an ELF firmware
with `-bios` and boots it at `0x80000000` through the ROM reset vector at
`0x1000`. Kernel loading with `-kernel` is not used by this machine model, and
`-bios none` is rejected because QEMU treats `none` as a firmware path.

`std.port.select_machine(.ShaktiC)` selects the machine:

- Console: Shakti UART at `0x00011300` (TX `+0x04`, RX `+0x08`, STATUS `+0x0C`;
  TX_FULL bit 1, RX_NOT_EMPTY bit 2; 9600 8N1 default).
- Tick: ACLINT mtimer at `0x02004000` (mtimecmp `+0`, mtime `+0x7FF8`) at 10 MHz;
  1000 Hz = 10000 ticks per period.
- Interrupts: the PLIC at `0x0c000000` has no wired source on this machine model
  (the Shakti UART has no IRQ line), so the shared probe's PLIC external-interrupt
  check is skipped and printed as
  `SKIP PLIC external interrupt (no wired PLIC source on QEMU shakti_c)`.

The probe runs 21 checks and halts in `wfi` (no test finisher); run it with a
timeout and check the summary line.

```sh
blood build --target riscv64imac apps/QemuShaktiCProbe -o /tmp/qemu-shakti-c.elf
timeout 30 qemu-system-riscv64 -M shakti_c -nographic -bios /tmp/qemu-shakti-c.elf
```

Expected output ends with `RTOS_RV64_SUMMARY PASS=21 FAIL=0 TICK_HZ=1000`.
