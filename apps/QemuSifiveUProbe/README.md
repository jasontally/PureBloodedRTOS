# QEMU sifive_u (RV64 U54) RTOS probe

Runs the shared 22-check PureBloodedRTOS probe on QEMU `sifive_u` using `riscv64imac`
(soft-float; QEMU's `sifive-u54` model has no F/D). `std.port.select_machine(.SifiveU)`
selects the 1 MHz CLINT timebase; console output uses the SiFive UART0 at `0x10010000`
and the PLIC UART0 interrupt source is 4. QEMU `sifive_u` has no SiFive test finisher, so
the probe halts in `wfi` after printing its summary; run it with a timeout and check the
summary line.

```sh
blood build --target riscv64imac apps/QemuSifiveUProbe -o /tmp/qemu-sifiveu.elf
timeout 25 qemu-system-riscv64 -M sifive_u -bios none -nographic \
    -kernel /tmp/qemu-sifiveu.elf -cpu sifive-u54
```

Expected output ends with `RTOS_RV64_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`.
