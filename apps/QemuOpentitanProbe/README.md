# QEMU opentitan (RV32 Ibex) RTOS probe

Runs the shared 22-check PureBloodedRTOS probe on QEMU `opentitan` using `riscv32imac`
(soft-float). QEMU resets to `0x20000400` in the 1 MiB flash region at `0x20000000`;
`opentitan.ld` keeps code/rodata in flash and places data/bss/heap plus a 16 KiB stack in
the 128 KiB SRAM at `0x10000000`.

`std.port.select_machine(.Opentitan)` selects the OpenTitan hardware path:

- Console: ibex-uart at `0x40000000` (CTRL `+0x10`, STATUS `+0x14`, WDATA `+0x1C`).
- Interrupt: PLIC at `0x48000000` (context 0 at `0x48200000`); UART0 TX-watermark is
  PLIC source 1, raised through `INTR_TEST`.
- Tick: ibex-timer at `0x40100000` (QEMU default 10 kHz timebase, so 1000 Hz = 10 ticks per
  period) driving the machine timer interrupt (`mcause` 7).
- QEMU's Ibex core has no `A` extension, so the RTOS port lock uses a plain acquire/release
  load/store path on OpenTitan; the shared probe does not execute LR/SC atomics.

There is no test finisher, so the probe prints its summary and halts in `wfi`; run it with a
timeout and check the summary line. QEMU prints an `xlrbr` extension warning on start; that is
expected.

```sh
blood build --target riscv32imac --linker-script apps/QemuOpentitanProbe/opentitan.ld \
    apps/QemuOpentitanProbe -o /tmp/qemu-opentitan.elf
timeout 30 qemu-system-riscv32 -M opentitan -nographic -kernel /tmp/qemu-opentitan.elf
```

Expected output ends with `RTOS_RV32_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`.
