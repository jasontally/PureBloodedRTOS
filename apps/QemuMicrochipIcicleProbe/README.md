# QEMU microchip-icicle-kit (PolarFire SoC) RTOS probe

Runs the shared 22-check PureBloodedRTOS probe on QEMU `microchip-icicle-kit` using
`riscv64imac` (soft-float; the boot hart is QEMU's `sifive-e51` management core, while
hart 1 is parked by the runtime `_start`). `std.port.select_machine(.MicrochipIcicle)`
selects the 1 MHz CLINT timebase; console output uses MMUART0 at `0x20000000`, a 16550 with
4-byte register stride (THR `+0`, IER `+4`, LSR `+0x14`). Its THR-empty interrupt is PLIC
source 90. QEMU's machine has no SiFive test finisher, so the probe prints its summary and
halts in `wfi`; run it with a timeout and check the summary line.

QEMU's default `hss.bin` firmware is not needed: `-bios none` with `-kernel` boots directly.

```sh
blood build --target riscv64imac apps/QemuMicrochipIcicleProbe -o /tmp/qemu-icicle.elf
timeout 30 qemu-system-riscv64 -M microchip-icicle-kit -bios none -nographic \
    -kernel /tmp/qemu-icicle.elf -cpu sifive-u54
```

QEMU prints a warning that the machine does not generate a device tree; that is expected.
Expected output ends with `RTOS_RV64_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`.
