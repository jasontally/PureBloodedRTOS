# QEMU sifive_u (RV64 U54) SMP RTOS probe

Two-hart SMP probe on QEMU `sifive_u` using `riscv64imac` (QEMU's `sifive-u54` model has no
F/D). Reuses the shared SMP probe and SiFive UART0 console path from `apps/QemuRiscvProbeKit`
with `std.port.select_machine(.SifiveU)` (1 MHz CLINT timebase, PLIC context 0, CLINT MSIP
cross-core yields).

```sh
blood build --target riscv64imac apps/QemuSifiveUSmpProbe -o /tmp/qemu-sifiveu-smp.elf
timeout 25 qemu-system-riscv64 -M sifive_u -bios none -nographic -smp 2 \
    -kernel /tmp/qemu-sifiveu-smp.elf -cpu sifive-u54
```

Expected output ends with `RTOS_RV64_SMP_SUMMARY PASS=5 FAIL=0 TICK_HZ=1000` (no test finisher
on `sifive_u`; the probe halts in `wfi`, so QEMU exits via the timeout).
