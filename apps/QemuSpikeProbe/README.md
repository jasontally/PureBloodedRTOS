# QEMU spike (RV64) RTOS probe

Runs the shared PureBloodedRTOS probe on QEMU `spike` using `riscv64imac`. QEMU `spike`
has 128 MiB RAM at `0x80000000`, CLINT at `0x02000000` (10 MHz), no PLIC, and no MMIO
UART: console output and exit use the HTIF device. QEMU locates HTIF from the ELF 8-byte
`tohost`/`fromhost` symbols; the RV64 runtime emits them as weak `.tohost` globals and
`spike.ld` places that section at `0x80080000` (the address used by the shared probe kit).

`std.port.select_machine(.Spike)` selects the machine. The probe runs 21 checks: all
shared checks pass, and the PLIC external interrupt check is skipped and printed as
`SKIP PLIC external interrupt (no PLIC on QEMU spike)` because the machine has no
interrupt controller. The probe exits QEMU through HTIF with the probe status code.

```sh
blood build --target riscv64imac --linker-script apps/QemuSpikeProbe/spike.ld \
    apps/QemuSpikeProbe -o /tmp/qemu-spike.elf
qemu-system-riscv64 -M spike -bios none -nographic \
    -kernel /tmp/qemu-spike.elf -cpu rv64
```

Expected output ends with `RTOS_RV64_SUMMARY PASS=21 FAIL=0 TICK_HZ=1000` and QEMU exits
with status 0.
