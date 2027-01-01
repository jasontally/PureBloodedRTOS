# QEMU virt RV64 RTOS probe

Single-hart PureBloodedRTOS probe for QEMU `virt` (`riscv64`). Build with the RV64-capable
compiler (fork branch `riscv64-port-v0.0.29`, targets `riscv64imafdc` / `riscv64imafdcv`):

```sh
blood build --target riscv64imafdcv apps/QemuRiscv64Probe -o /tmp/qemu-probe.elf
qemu-system-riscv64 -M virt -bios none -nographic -kernel /tmp/qemu-probe.elf \
    -cpu rv64,v=true,vlen=256
```

Expected summary: `RTOS_RV64_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`. That covers startup/yield,
vector/SIMD context switch (RVV 1.0 on `riscv64imafdcv`; `vlen=128/256/512` and `-cpu rva23u64`
also pass), PLIC external interrupt (NS16550 THRE source 10), preemptive tick, queues,
notifications, events, streams, timers, critical sections, and a 6 s ping-pong smoke.

For `riscv64imafdc` (no V) use `-cpu rv64` and expect pass 22 as well; the vector test then
runs on the scalar `simd` lowering.
