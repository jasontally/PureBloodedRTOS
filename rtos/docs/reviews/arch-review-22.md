# Architecture review 22 — QEMU k230 probe, ns16550 console, platform docs

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read (commit `15330ea`):
- `git show 15330ea` (full diff, all 10 files)
- `apps/QemuK230Probe/{k230.ld:1-72,main.blood:1-5,README.md:1-29,package.blood}`
- `apps/QemuRiscvProbeKit/main.blood` changed hunks only
- Docs diffs: `docs/qemu-riscv-platforms.md`, `rtos/README.md`, `rtos/docs/port.md`, root `README.md`, `workspace.blood`
- Grep for `K230` in `rtos/`, `port`, `std/`

Findings and resolution:
- Low (note), `k230.ld:42`: `__global_pointer$` is placed after `.data` alignment, not at the usual `.sdata` position. Matches the compiler default linker script pattern; harmless for the probe (22/22 PASS). No change needed.
- Low (note), `k230.ld:64-66`: heap ends at `stack_top - 64K` (`0x10000000`); bounds correct. `.tohost` section (`k230.ld:58`) is unused on K230 (no HTIF) but kept so the runtime's weak `.tohost` symbols do not land as an orphan section overlapping the heap. No change needed.
- Note: `Machine.K230` is absent from the shallow `~/blood/std` clone (release tag); author's rebuilt fork compiler provides it and `blood check` passed.
- None: reset target `0x08000000` inside 2 GiB DDR (first 128 MiB), startup symbols, docs command and `-bios` M-mode/no-OpenSBI-DTB claim match the ELF-as-`-bios` path, other machine branches unchanged, platform table and rank 8 Done/rank 9 Next match probe values.

Author verification: `blood check` rtos and all probe packages ok; `blood lint` 0 findings; `blood test rtos` 91/91; QEMU PASS: k230 22/22 (`RTOS_RV64_SUMMARY PASS=22 FAIL=0 TICK_HZ=1000`), RV64 virt single 22/22 + SMP 5/5, sifive_u single 22/22 + SMP 5/5, microchip-icicle-kit 22/22, spike 21/21, RV32 virt imafc/imac 22/22, sifive_e 10/10, opentitan 22/22. No blocker/high/medium findings.
