# QEMU milkv-duo (RV64 CV1800B C906) RTOS probe

Runs the shared 22-check PureBloodedRTOS probe on QEMU `milkv-duo` using `riscv64imafdc`.
The CV1800B has 64 MiB RAM at `0x80000000`; `milkv_duo.ld` keeps code/data/bss/heap and a
64 KiB stack inside that window, and the boot ROM at `0x04400000` jumps to the ELF entry
`0x80000000`. Boot it with `-bios none -kernel`.

`std.port.select_machine(.MilkvDuo)` selects milkv-duo hardware:

- Console: DesignWare APB UART0 at `0x04140000` with 4-byte register stride (THR `+0`,
  LCR `+0x0C`, LSR `+0x14`, IER `+4`).
- Interrupt: PLIC at `0x70000000` (context 0 threshold `0x70200000`, claim `0x70200004`);
  UART0 THRE is PLIC source 44.
- Tick: ACLINT machine timer at `0x74000000` (mtimecmp `+0x4000`, mtime `+0xBFF8`) at
  10 MHz; 1000 Hz = 10000 ticks per period.

There is no test finisher, so the probe prints its summary and halts in `wfi`; run it with a
timeout and check the summary line. QEMU prints a `zfa` extension warning on start; that is
expected.

```sh
blood build --target riscv64imafdc --linker-script apps/QemuMilkvDuoProbe/milkv_duo.ld \
    apps/QemuMilkvDuoProbe -o /tmp/qemu-milkv-duo.elf
timeout 25 qemu-system-riscv64 -M milkv-duo -bios none -nographic \
    -kernel /tmp/qemu-milkv-duo.elf
```

Expected output ends with `RTOS_RV64_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`.
