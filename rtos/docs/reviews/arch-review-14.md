# Architecture review 14 — QEMU RV64 SMP probe, PLIC IRQ test, and platform ranking

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `e5b6bb0`):
- `rtos/port/esp32c6.blood`, `workspace.blood`, `apps/QemuRiscv64SmpProbe/{package,main}.blood` lines 1–305, `apps/QemuRiscv64Probe/{main,README}.md` changed hunks, `apps/QemuRiscv64SmpProbe/README.md`, `docs/qemu-riscv-platforms.md`, `rtos/README.md`, `rtos/docs/port.md`
- `rg` for `PortMode` / `port_dual_core` usage across the repo

Findings:
- Low, `rtos/port/esp32c6.blood:11`: `!= 1u32` made unknown/future modes dual-core. Fixed to explicit `mode == 0 || mode == 2` (commit after review).
- Low, `apps/QemuRiscv64SmpProbe/main.blood`: dead root-id reconstruction branch duplicated queue setup. Fixed by a shared `new_state()` constructor used by `main` and the fallback (commit after review).
- Low, `apps/QemuRiscv64Probe/main.blood`: UART ISR calls `with_probe` (`std.port.with_root`) in ISR context; ISR-safe in this single-writer path (interrupts masked, controller not concurrently mutating) and exercised by QEMU PASS, but not a general ISR lock contract. Left as a probe-only pattern; production ISR users should only touch lock-free state.
- Info, `docs/qemu-riscv-platforms.md`: QEMU 11.2 machine list and ranking were not re-verified by the reviewer.

Author verification: `blood check` and `blood lint` on rtos/apps ok/0; `blood test rtos` 91/91; QEMU single-hart probe PASS 22/22 on riscv64imafdcv vlen=128/256/512 and rva23u64; 2-hart SMP probe PASS 5/5 on riscv64imafdc and riscv64imafdcv (vlen=256, rva23u64). No blocker or high findings.
