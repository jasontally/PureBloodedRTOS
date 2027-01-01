# Architecture review 17 — QEMU sifive_u RV64 single-hart and SMP probes

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `a0df885`, diff/stat and changed sections):
- `apps/QemuRiscvProbeKit/main.blood` lines 1–60, 130–210, 510–530, 790–1170
- thin `apps/QemuRiscv64Probe`, `QemuRiscv32Probe`, `QemuRiscv64SmpProbe` mains; new `apps/QemuSifiveUProbe`, `apps/QemuSifiveUSmpProbe`
- `workspace.blood`, `docs/qemu-riscv-platforms.md`, `rtos/README.md`

Findings and resolution:
- Low: six repeated `std.port.current_machine() is std.port.Machine.SifiveU` checks. Fixed with `priv fn is_sifive()` helper in `QemuRiscvProbeKit` (commit after review).
- Low: `QemuRiscv64SmpProbe/package.blood` drops direct `purebloodedrtos` dep. Confirmed intended: its thin `main.blood` only calls `qemuriscvprobekit.run_smp_probe(.QemuVirt)`, and the kit declares the `purebloodedrtos` dep.
- Note: sifive_u UART0/PLIC source 4/1 MHz CLINT assumptions match the README and author's QEMU PASS runs (not independently checked against QEMU source by reviewer).
- No findings: duplicated probe logic removed (SMP body moved once into the kit); RV32/RV64 virt behavior unchanged (`init_console` and machine checks no-op on virt, UART IRQ source 10); `finish` halts in `wfi` only for sifive_u.

Author verification: `blood check` on rtos and all probe packages ok; `blood lint` 0 findings; `blood test rtos` 91/91; QEMU PASS: RV64 virt single 22/22, RV64 virt SMP 5/5, RV32 imafc 22/22, RV32 imac 22/22, QEMU sifive_u single 22/22 and 2-hart SMP 5/5 (`riscv64imac`, `-cpu sifive-u54`). No blocker or high findings.
