# Architecture review 20 — QEMU spike HTIF probe and platform documentation

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `acf17af`):
- `git show acf17af` for all 10 changed files
- `apps/QemuSpikeProbe/{spike.ld:1-73,package.blood:1-9,main.blood:1-5,README.md:1-22}`
- `apps/QemuRiscvProbeKit/main.blood` hunks: constants 1–20, `is_spike`/`htif_*` 24–42, `uart_tx_byte` 71–80, `finish` 120–135, `dyn` 264–270, PLIC block 588–610
- Docs diffs: `docs/qemu-riscv-platforms.md`, `rtos/README.md`, `rtos/docs/port.md`, root `README.md`, `workspace.blood`
- Reviewer did not read the runtime source emitting `.tohost` symbols; author verified it in `compiler/llvm/runtime/riscv64.blood` and ELF symbols (`tohost` 0x80080000, `fromhost` 0x80080008, size 8, WEAK).

Findings and resolution:
- Low, `spike.ld:59-61`: hard-coded `.tohost` address must match `SPIKE_TOHOST`; no assert that `.bss` ends below it. Fixed: added `ASSERT(__bss_end <= 0x80080000, ...)` and `ASSERT(tohost == 0x80080000 && fromhost == 0x80080008, ...)`; rebuilt and re-ran spike 21/21 (commit after review).
- Low, `README.md:6`: runtime weak `.tohost` claim unchecked by reviewer. Verified by author against `riscv64.blood` + `llvm-readelf -s`; no doc change needed.
- Info/None: spike layout (RAM end 0x88000000, 64 KiB stack below it, heap between `.tohost` and stack), HTIF encodings (console device 1 cmd 1; exit device 0 cmd 0 `(code<<1)|1`, low word before high), honest SKIP for no PLIC (21 passes documented), other machine paths unchanged, docs consistent.

Author verification after fixes: `blood check` on rtos and all probe packages ok; `blood lint` 0 findings; `blood test rtos` 91/91; QEMU PASS: spike 21/21 (`RTOS_RV64_SUMMARY PASS=21 FAIL=0 TICK_HZ=1000`, exit 0), RV64 virt single 22/22, RV64 virt SMP 5/5, sifive_u single 22/22 and SMP 5/5, microchip-icicle-kit 22/22, sifive_e 10/10, RV32 virt imafc/imac 22/22. No blocker/high/medium findings.
