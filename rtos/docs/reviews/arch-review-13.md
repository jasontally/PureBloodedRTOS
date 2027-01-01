# Architecture review 13 — QEMU virt RV64 port facts and word-size handling

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (diff `66ec3ed..981b5c9`, merged as `bf616ce`):
- `rtos/port/common.blood` lines ~63–82, 218–230, 738–741
- `rtos/port/esp32c6.blood` lines 1–12
- `rtos/port/esp32s3.blood` lines 9–13
- `workspace.blood` lines 16–22
- `apps/QemuRiscv64Probe/package.blood` lines 1–9
- Cross-checks: `rg PORT_STACK_WORD_BYTES`, `std/port.blood` context bounds signature, `rtos/scheduler.blood`

Findings:
- Low, `rtos/port/common.blood:226`: `context_stack_bounds` returns `(u64, u32)` on the pinned 0.0.29 toolchain (`workspace.blood` pin verified 0.0.29) so the `base` arithmetic matches. No change.
- Low, `rtos/docs/port.md`: still named removed `PORT_STACK_WORD_BYTES`; fixed to describe `port_stack_word_bytes()` and the QEMU virt RV64 port (commit after review). `rtos/docs/reviews/arch-review-10.md` is historical and left as written.
- Info, `rtos/port/common.blood:66–69`: `port_stack_word_bytes()` reads `PortMode` at run time, matching the existing `port_dual_core()` pattern.
- Info, `workspace.blood:19` and `apps/QemuRiscv64Probe/package.blood`: member registered; probe package has `caps: []` and one dependency.

Author verification: QEMU `virt` PureBloodedRTOS probe (riscv64imafdc and riscv64imafdcv, vlen=256 and vlen=512 on the vector target) PASS 21/21, `RTOS_RV64_SUMMARY PASS=21 FAIL=0 TICK_HZ=1000`; ESP32 hardware not rerun for this change. No blocker or high findings.
