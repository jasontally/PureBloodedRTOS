# QEMU xiangshan-kunminghu (RV64) RTOS probe

Runs the shared PureBloodedRTOS probe on QEMU `xiangshan-kunminghu` using `riscv64imafdc`.
The default 128 MiB RAM at `0x80000000` matches the compiler's default RV64 linker script.
The boot ROM at `0x1000` jumps to `0x80000000`; pass the ELF as `-bios` (QEMU rejects
`-bios none` for this machine).

`std.port.select_machine(.XiangshanKunminghu)` selects the machine:

- Console: NS16550-compatible serial at `0x310b0000` with 4-byte register stride (THR `+0`,
  LCR `+0x0C`, LSR `+0x14`, IER `+4`).
- Tick: ACLINT at `0x38000000` (msip `+0`, mtimecmp `+0x4000`, mtime `+0xBFF8`) at 1 MHz;
  1000 Hz = 1000 ticks per period.
- Interrupts: no PLIC (AIA APLIC/IMSIC instead), so the PLIC external-interrupt check is
  skipped and printed as `SKIP PLIC external interrupt (no PLIC on QEMU xiangshan-kunminghu)`.

The probe runs 21 checks and halts in `wfi`; run it with a timeout and check the summary.

```sh
blood build --target riscv64imafdc apps/QemuXiangshanKunminghuProbe -o /tmp/qemu-xiangshan.elf
timeout 25 qemu-system-riscv64 -M xiangshan-kunminghu -bios /tmp/qemu-xiangshan.elf -nographic
```

Expected output ends with `RTOS_RV64_SUMMARY PASS=21 FAIL=0 TICK_HZ=1000`.
