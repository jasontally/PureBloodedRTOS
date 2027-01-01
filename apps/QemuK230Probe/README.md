# QEMU k230 (RV64 C908) RTOS probe

Runs the shared 22-check PureBloodedRTOS probe on QEMU `k230` using `riscv64imafdc`.
The K230 boot ROM jumps to `0x08000000` in DDR RAM; `k230.ld` links the probe there and
the ELF is supplied as QEMU's `-bios` image, so the RTOS starts directly in M-mode without
OpenSBI or a DTB. QEMU rejects `-bios none` for direct boot; passing the RTOS ELF is the
firmware boot path.

`std.port.select_machine(.K230)` selects K230 hardware:

- Console: ns16550 at `0x91400000` with 4-byte register stride (THR `+0`, LCR `+0x0C`,
  LSR `+0x14`, IER `+4`).
- Interrupt: PLIC at `0xF00000000` (context 0 threshold `0xF00200000`, claim `0xF00200004`);
  UART0 THRE is PLIC source 16.
- Tick: ACLINT machine timer at `0xF04000000` (mtimecmp `+0x4000`, mtime `+0xBFF8`) at
  10 MHz; 1000 Hz = 10000 ticks per period.
- Linker script places code/data/bss/heap and a 64 KiB stack in the first 128 MiB of the
  2 GiB DDR window starting at `0x08000000`.

There is no test finisher, so the probe prints its summary and halts in `wfi`; run it with a
timeout and check the summary line.

```sh
blood build --target riscv64imafdc --linker-script apps/QemuK230Probe/k230.ld \
    apps/QemuK230Probe -o /tmp/qemu-k230.elf
timeout 25 qemu-system-riscv64 -M k230 -bios /tmp/qemu-k230.elf -nographic
```

Expected output ends with `RTOS_RV64_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`.
