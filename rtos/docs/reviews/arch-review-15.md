# Architecture review 15 — QEMU virt RV32 RTOS probe

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `81396bb`, diff hunks):
- `apps/QemuRiscv32Probe/package.blood`, `apps/QemuRiscv32Probe/main.blood`, `apps/QemuRiscv32Probe/README.md`
- `docs/qemu-riscv-platforms.md` rank-2 row, `rtos/README.md` and `rtos/docs/port.md` changed hunks, `workspace.blood`

Findings:
- Low, `apps/QemuRiscv32Probe/main.blood` `dyn()`: reads UART RBR (`0x10000000`) as a dynamic seed, which pops a received byte if input were present. Harmless for this input-free probe; left as is (test-only entropy substitute, no console input sent).
- Low, `apps/QemuRiscv32Probe/README.md`: example output path uses `/tmp`; acceptable documentation shorthand for a manual run, no code change.
- None for manifest, workspace member, rank table, README/port doc wording.

Author verification: `blood check` and `blood lint` on rtos and the RV32 probe: ok / 0 findings; QEMU riscv32 virt probe PASS 22/22 on `riscv32imafc` and `riscv32imac` (`RTOS_RV32_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`); RV64 single-hart probe PASS 22/22 and 2-hart SMP PASS 5/5 re-run unchanged. No blocker or high findings.
