# Architecture review 24 — QEMU riscv-server-ref probe and platform docs

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `2ea4db7`):
- `git show 2ea4db7` (all 9 files)
- `apps/QemuRiscvServerRefProbe/{main.blood:1-5,package.blood:1-9,README.md:1-25}`
- `apps/QemuRiscvProbeKit/main.blood:45-50,187-192,667-680`

Findings and resolution:
- Medium (process note), `std.port.Machine.RiscvServerRef`: reviewer searched the shallow `~/blood` clone and installed share and could not confirm the enum variant. Author confirms it is defined in the compiler fork branch `riscv64-port-v0.0.29` `std/port.blood` (commit `dc93c5f3b`) and validated by `blood check` and the QEMU probe; no change needed.
- Low: probe expects 21 checks (22 minus skipped PLIC); SKIP line is printed outside pass count and matches README. No change.
- Low: `QemuRiscvProbeKit/main.blood:188-191` wraps the `wfi` condition across lines; behavior correct, formatting only.
- None: spike SKIP text unchanged; other machine branches unchanged; default 128 MiB RAM at `0x80000000` and `-bios none -kernel` match README; docs rank 10 Done/rank 11 Next and README list consistent.

Author verification: `blood check` rtos and all probe packages ok; `blood lint` 0 findings; `blood test rtos` 91/91; QEMU PASS: riscv-server-ref 21/21 (`RTOS_RV64_SUMMARY PASS=21 FAIL=0 TICK_HZ=1000`), milkv-duo 22/22, k230 22/22, microchip-icicle-kit 22/22, spike 21/21, RV64 virt single 22/22 + SMP 5/5, sifive_u single 22/22 + SMP 5/5, RV32 virt imafc/imac 22/22, sifive_e 10/10, opentitan 22/22. No blocker/high findings.
