# Architecture review 25 — QEMU tt-atlantis / xiangshan-kunminghu probes, platform list end

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `f0d724b`):
- `git show f0d724b` for all 12 changed files including full `QemuRiscvProbeKit/main.blood` diff and docs
- `apps/QemuTtAtlantisProbe/{tt_atlantis.ld:1-73,package.blood,main.blood,README.md}`
- `apps/QemuXiangshanKunminghuProbe/{package.blood,main.blood,README.md}`

Findings and resolution:
- Low, `docs/qemu-riscv-platforms.md` rank 12: "no known users" claim unsourced; changed to "Deprecated and unmaintained in QEMU" (commit after review).
- Low, `QemuXiangshanKunminghuProbe/README.md`: default 128 MiB script claim not checked by reviewer. Author confirmed the compiler default RV64 linker script is ORIGIN 0x80000000 LENGTH 128M; probe passes 21/21 using it. No change needed.
- None: `tt_atlantis.ld` origin 0x0, 128M length, stack top, `.tohost`/heap/bss asserts; thin probe mains; PLIC SKIP branches; stride-4 UART base selector; other machine branches unchanged; honest SKIP/21 pass counts; platform expansion stops at rank 11 and shakti_c is not planned.

Author verification after fixes: `blood check` rtos and all probe packages ok; `blood lint` 0 findings; `blood test rtos` 91/91; QEMU PASS: tt-atlantis 21/21 (`RTOS_RV64_SUMMARY PASS=21 FAIL=0 TICK_HZ=1000`), xiangshan-kunminghu 21/21, riscv-server-ref 21/21, milkv-duo 22/22, k230 22/22, microchip-icicle-kit 22/22, spike 21/21, RV64 virt single 22/22 + SMP 5/5, sifive_u single 22/22 + SMP 5/5, RV32 virt imafc/imac 22/22, sifive_e 10/10, opentitan 22/22. No blocker/high/medium findings.
