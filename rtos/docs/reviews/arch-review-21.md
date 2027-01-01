# Architecture review 21 — QEMU opentitan probe, ibex UART/timer, no-A lock path

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `bbfacdf`):
- `git show bbfacdf` (full diff, all 11 files)
- `apps/QemuOpentitanProbe/{opentitan.ld:1-70,main.blood:1-5,package.blood:1-9}`
- `apps/QemuRiscvProbeKit/main.blood` hunks: console, IE, `uart_irq_trigger`, `uart_tx_byte`, `finish`, `dyn`, PLIC controller section
- `rtos/port/common.blood` `try_lock_once` hunk
- Docs diffs: `docs/qemu-riscv-platforms.md`, `rtos/docs/port.md`, root `README.md`

Findings and resolution:
- Low, `opentitan.ld:8-10`: flash `0x20000400` + `0xFFC00` = 1 MiB flash, RAM `0x10000000` + 128 KiB, ASSERT covers bss + 16 KiB stack. Verified correct; `_start` comes from the runtime `.text.init` (reset vector 0x20000400) and the probe ran from flash.
- Note, `rtos/port/common.blood` `try_lock_once`: no-A path is correct only if no ISR takes the lock; kernel ISR tick path calls `port_lock` with local interrupts masked and preserves the previous task's lock acquisition only outside ISR re-entry, and the QEMU probe passed 22/22 on Ibex (which traps on LR/SC/AMO). No disassembly audit was done by the reviewer; author's probe run confirms the executed path has no A instructions.
- None: ibex-uart offsets (CTRL +0x10, STATUS +0x14, WDATA +0x1C, INTR_STATE/ENABLE/TEST +0/+4/+8, RDATA +0x18), PLIC source 1 path, other machine branches unchanged, docs table/rank 7 Done and rank 8 Next match code.

Author verification: `blood check` rtos and all probe packages ok; `blood lint` 0 findings; `blood test rtos` 91/91; QEMU PASS: opentitan 22/22 (`RTOS_RV32_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`), RV32 virt imafc/imac 22/22, sifive_e 10/10, RV64 virt single 22/22 + SMP 5/5, sifive_u single 22/22 + SMP 5/5, microchip-icicle-kit 22/22, spike 21/21. No blocker/high/medium findings.
