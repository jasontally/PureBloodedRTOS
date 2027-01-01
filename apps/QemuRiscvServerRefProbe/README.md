# QEMU riscv-server-ref (RV64) RTOS probe

Runs the shared PureBloodedRTOS probe on QEMU `riscv-server-ref` using `riscv64imafdc`.
The default 128 MiB RAM at `0x80000000` matches the compiler's default RV64 linker script;
`-bios none -kernel` boots the ELF directly at `0x80000000`.

`std.port.select_machine(.RiscvServerRef)` selects the machine:

- Console: NS16550 at `0x10000000` with byte registers (THR `+0`, IER `+1`, LSR `+5`).
- Tick: ACLINT mtimer at `0x02000000` (mtimecmp `+0`, mtime `+0x7FF8`) at 10 MHz; 1000 Hz
  = 10000 ticks per period.
- Interrupts: the machine has no PLIC (AIA APLIC/IMSIC devices exist instead), so the
  shared probe's PLIC external-interrupt check is skipped and printed as
  `SKIP PLIC external interrupt (no PLIC on QEMU riscv-server-ref)`.

The probe runs 21 checks and exits to `wfi` (no test finisher); run it with a timeout and
check the summary line.

```sh
blood build --target riscv64imafdc apps/QemuRiscvServerRefProbe -o /tmp/qemu-server-ref.elf
timeout 25 qemu-system-riscv64 -M riscv-server-ref -bios none -nographic \
    -kernel /tmp/qemu-server-ref.elf
```

Expected output ends with `RTOS_RV64_SUMMARY PASS=21 FAIL=0 TICK_HZ=1000`.
