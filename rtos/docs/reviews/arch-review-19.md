# Architecture review 19 — QEMU microchip-icicle-kit probe and MMUART0 console

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `e175f26`):
- `git show e175f26` (full diff)
- `apps/QemuMicrochipIcicleProbe/{main.blood,package.blood,README.md}` (whole files)
- `apps/QemuRiscvProbeKit/main.blood` changed hunks lines ~1–60, 98–106, 175–182, 236–242, 552–570
- `docs/qemu-riscv-platforms.md` rows 5–6, `workspace.blood` line 28, `rtos/README.md`, `rtos/docs/port.md` changed hunks

Findings and resolution:
- Low, `QemuRiscvProbeKit/main.blood:239-241`: microchip `dyn` read RBR at +0 without checking LSR Data Ready (bit 0); harmless for the seed mix. Fixed to mix in a byte only when LSR bit 0 is set (non-blocking), else return seed (commit after review).
- Info, `docs/qemu-riscv-platforms.md` row 5 and `rtos/docs/port.md`: "RV64 IRQ table holds 192 sources" lacked a code reference. Reworded to name the `std.port` RV64 192 IRQ slots per hart allocation (commit after review).
- Checked and OK: single shared `uart_irq_ie_write` for ISR, PLIC test and all three machines; MMUART 16550 regshift=2 offsets THR +0, IER +4, LSR +0x14, THRE bit 5, THRI value 2; PLIC source 90 only on microchip branch; `finish` halts in `wfi` for microchip; sifive_u/sifive_e/virt logic unchanged; README commands/summary match code.

Author verification after fixes: `blood check` on rtos and all probe packages ok; `blood lint` 0 findings; `blood test rtos` 91/91; QEMU PASS: microchip-icicle-kit 22/22 (`RTOS_RV64_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`), RV64 virt single 22/22, RV64 virt SMP 5/5, sifive_u single 22/22 and SMP 5/5, sifive_e 10/10, RV32 virt imafc/imac 22/22. No blocker/high/medium findings.
