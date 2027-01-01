# QEMU virt RV32 RTOS probe

Single-core PureBloodedRTOS probe for QEMU `virt` (`riscv32`) using the existing
`riscv32imac` / `riscv32imafc` targets. The firmware calls `std.port.select_machine(.QemuVirt)`
before `init`, selecting the CLINT/PLIC QEMU `virt` machine (PortMode 3) instead of the default
ESP32-C6 SYSTIMER/PLIC path.

```sh
blood build --target riscv32imafc apps/QemuRiscv32Probe -o /tmp/qemu-probe-rv32.elf
qemu-system-riscv32 -M virt -bios none -nographic -kernel /tmp/qemu-probe-rv32.elf
```

Expected summary: `RTOS_RV32_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`. It covers startup/yield,
scalar `simd` context switch, PLIC external interrupt (NS16550 THRE source 10), preemptive tick
and time slicing, queues, notifications, events, streams, timers, critical sections, and a 6 s
ping-pong smoke. Both `riscv32imafc` and `riscv32imac` pass; hard-float tasks need stack room
for the 272-byte FPU context frame.
