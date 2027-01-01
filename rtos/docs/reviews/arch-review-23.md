# Architecture review 23 — QEMU milkv-duo probe, shared stride-4 UART helper, docs

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `809ad91`):
- `git show 809ad91` (all 10 files)
- `apps/QemuMilkvDuoProbe/{main.blood,package.blood,milkv_duo.ld,README.md}` (full)
- `apps/QemuK230Probe/k230.ld:58-66` for comparison

Findings and resolution:
- Low, `milkv_duo.ld:66-67`: ASSERT covered `__bss_end <= __blood_heap_end` only; `.tohost`/heap start not bounded. Added `ASSERT(__blood_heap_start <= __blood_heap_end, ...)` to both `milkv_duo.ld` and `k230.ld` (shared gap); rebuilt and re-ran both probes 22/22 (commit after review).
- Low, README row/claim that boot ROM `0x04400000` jumps to `0x80000000`: author verified QEMU reset vector at `0x04400000` loads the kernel entry and the probe ran from `0x80000000` (`-bios none -kernel`). No change needed.
- Cosmetic, `rtos/docs/port.md` wrap and long line in `docs/qemu-riscv-platforms.md` probe list: fixed (commit after review).
- None: 64 MiB RAM, stack/heap bounds, `.tohost` placement; `is_ns16550_stride4()`/`ns16550_stride4_base()` keep K230 at `0x91400000` and add milkv `0x04140000` with matching LCR/THR/LSR/IER offsets; `finish` `wfi`; PLIC source 44 with IE 2; workspace and README table entries consistent.

Author verification after fixes: `blood check` rtos and all probe packages ok; `blood lint` 0 findings; `blood test rtos` 91/91; QEMU PASS: milkv-duo 22/22 (`RTOS_RV64_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`), k230 22/22, microchip-icicle-kit 22/22, spike 21/21, RV64 virt single 22/22 + SMP 5/5, sifive_u single 22/22 + SMP 5/5, RV32 virt imafc/imac 22/22, sifive_e 10/10, opentitan 22/22. No blocker/high/medium findings.
