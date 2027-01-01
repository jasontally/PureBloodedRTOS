# QEMU virt RV64 SMP RTOS probe

Two-hart PureBloodedRTOS probe for QEMU `virt` (`riscv64`), exercising per-hart CLINT timers,
CLINT MSIP cross-core yields, per-hart PLIC contexts, and secondary-hart startup through
`std.port.start_core1`.

```sh
blood build --target riscv64imafdc apps/QemuRiscv64SmpProbe -o /tmp/qemu-smp-probe.elf
qemu-system-riscv64 -M virt -bios none -nographic -smp 2 -kernel /tmp/qemu-smp-probe.elf \
    -cpu rv64
```

Expected summary: `RTOS_RV64_SMP_SUMMARY PASS=5 FAIL=0 TICK_HZ=1000`:
cross-core queue wake, cross-core task notification, per-hart CLINT tick on core 1, queue
ping-pong across both harts, and a preemptive delayed higher-priority wake on core 1.
`riscv64imafdcv` with `-cpu rv64,v=true,vlen=256` (or `-cpu rva23u64`) passes the same 5 checks.
