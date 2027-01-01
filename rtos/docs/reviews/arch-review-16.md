# Architecture review 16 — QEMU RISC-V probe reuse (QemuRiscvProbeKit)

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `e2b39d7`, diff and kit vs pre-commit RV64/RV32):
- `apps/QemuRiscvProbeKit/{package,main}.blood`
- `apps/QemuRiscv64Probe/main.blood`, `apps/QemuRiscv32Probe/main.blood`
- `apps/QemuRiscv64SmpProbe/{main,package}.blood`
- `workspace.blood`

Findings and resolution:
- Medium, `QemuRiscvProbeKit/main.blood`: `select_machine(.QemuVirt)` now runs for RV64 too. Confirmed no-op: `std.port.select_machine` returns early when `port_wide()` (RV64 `PortMode == 2`); RV64 probes re-ran PASS after the call. Added a clarifying comment in `run_single_hart` (commit `6749b1a`).
- Low, spin-task stacks grew from 256 to 512 words for RV64 too (needed for 272-byte FPU frames on hard-float RV32). Comment now states the RV64 headroom is intentional (commit `6749b1a`).
- Info: RV32/RV64 checks, order, and summary labels are identical apart from the `is64` tag; deps reference only workspace members; SMP probe keeps only thin helper aliases.

Author verification: `blood check` on rtos and all QEMU probe packages ok; `blood lint` 0 findings; QEMU probes PASS: RV64 single 22/22, RV64 SMP 5/5, RV32 imafc 22/22, RV32 imac 22/22. No blocker or high findings.
