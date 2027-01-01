# QEMU sifive_e (RV32 E31) RTOS probe

Runs a compact 10-check PureBloodedRTOS probe on QEMU `sifive_e` using `riscv32imac`.
QEMU's `sifive_e` has only 16 KiB of DTIM RAM at `0x80000000` and resets through a
mask ROM at `0x1000` that jumps to XIP flash at `0x20400000`; `sifive_e.ld` places
code/rodata in XIP flash and `.data`/`.tdata`/`.bss` plus task stacks and heap in the
16 KiB DTIM.

`std.port.select_machine(.SifiveE)` selects the 32.768 kHz CLINT timebase, so the
probe runs at 1024 Hz (32 ticks per tick period). The console is the SiFive UART0 at
`0x10013000`; its TX-watermark interrupt is PLIC source 3. There is no SiFive test
finisher, so the probe prints its summary and halts in `wfi`; run it with a timeout
(or check for the summary line).

```sh
blood build --target riscv32imac --linker-script apps/QemuSifiveEProbe/sifive_e.ld \
    apps/QemuSifiveEProbe -o /tmp/qemu-sifivee.elf
timeout 20 qemu-system-riscv32 -M sifive_e -nographic \
    -kernel /tmp/qemu-sifivee.elf -cpu sifive-e31
```

Expected output ends with `RTOS_SIFIVE_E_SUMMARY PASS=10 FAIL=0 TICK_HZ=1024`.

Checks: startup/CLINT tick/delay; PLIC UART0 external interrupt; tick-hook/delayed
wake while idle runs; queue blocking receive from ISR; queue tick timeout; queue
nonblocking full/empty; task notification wake from ISR; event-group mask wake from
ISR; event-group timeout; tick under a critical section. The probe needs only the
controller task and the kernel idle task because blocking waits are woken by the
CLINT tick hook through the RTOS `*_from_isr` APIs.
