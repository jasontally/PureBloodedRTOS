# Architecture review 18 — QEMU sifive_e RV32 probe and shared SiFive UART console

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `fa93d22`):
- `apps/QemuSifiveEProbe/{main.blood,package.blood,sifive_e.ld,README.md}` (whole files; main lines 1–288)
- `apps/QemuRiscvProbeKit/main.blood` diff hunks lines 1–20, 35–75, 140–150, 210–220, 520–540
- `docs/qemu-riscv-platforms.md`, `rtos/README.md`, `rtos/docs/port.md`, `workspace.blood` (diff hunks)

Findings and resolution:
- Medium, `QemuSifiveEProbe/main.blood`: probe hardcoded `SIFIVE_UART_BASE = 0x10013000` and IE offset `+0x10`, duplicating the kit's private `sifive_uart_base()`. Fixed by exposing `pub fn sifive_ie_write(value: u32)` in `QemuRiscvProbeKit`; the probe and kit IRQ paths now use it and the probe's local base constant is gone (commit after review).
- Low, `sifive_e.ld`: flash comment named 0x20000000 while `FLASH` origin is 0x20400000 (QEMU XIP is 0x20000000..0x3fffffff; mask ROM jumps to 0x20400000). Comment now states the XIP range, reset target, and 2 MiB budget from 0x20400000 (commit after review).
- Low, `sifive_e.ld` ASSERT only covered bss + stack: task stacks are allocated from the heap. Added `ASSERT(__blood_heap_end - __blood_heap_start >= 4096, ...)` and documented that stacks and heap share DTIM (commit after review).
- Low, reviewer did not trace the `*_from_isr` calls/lock claim into RTOS source. Author checked: `tick_isr` calls the tick hook outside `port_lock`, broken by the hook's own `*_from_isr` port lock; probe passes end-to-end on QEMU.
- Checked and OK: `is_sifive`, `finish`, `dyn`, `irq_src` for both machines; sifive_u base `0x10010000`, virt/RV64/RV32 paths unchanged; 1024 Hz matches 32 ticks at 32.768 kHz; docs/README/workspace claims match code.

Author verification after fixes: `blood check` on rtos and all probe packages ok; `blood lint` 0 findings; `blood test rtos` 91/91; QEMU PASS: sifive_e 10/10, RV64 virt single 22/22, RV64 virt SMP 5/5, sifive_u single 22/22 and SMP 5/5, RV32 virt imafc/imac 22/22. No blocker/high findings.
