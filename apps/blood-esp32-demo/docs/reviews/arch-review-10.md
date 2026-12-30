# Architecture review 10: extract device-neutral Ichor/Crimson core

Fresh Haiku 5.5 reviewers (`opencode-go/claude-haiku-5-5#low`):
- First pass on workspace/core extraction, S3 package dependency and prefixed
  call sites: APPROVE WITH NOTES (medium: duplicated shared offsets).
- Focused re-review on canonical offsets and call sites: APPROVE WITH NOTES
  (no findings; duplicate constants removed).

Changes:
- New `core/` package `blooddemocore` (`caps: []`, no deps) owns the pure
  Ichor Skimmer visuals/game + Crimson Synth DSP moved from `blood/demo.blood`.
- Core owns shared visual/audio state offsets (`P_UI_TOUCHSEQ`, `P_VOL_*`,
  `P_MIC_LEVEL`, `BG_WORDS`); platform/memory removed their copies and all
  references go through `blooddemocore.*` (single source of truth).
- Root `workspace.blood` members `["core", "blood"]`, toolchain 0.0.26;
  S3 app depends on `../core`; root `package.lock` generated (12 verified deps),
  member lock removed.
- Fixed 360x360 geometry is unchanged in this step; parameterized geometry and
  thin C6 row-streaming runner are the next refactor step.

Evidence:
- `blood-dev test --frozen` at workspace root: 14/14 passed.
- `blood-dev check`: ok; `blood-dev lint`: 0 findings.
- Cross-compile check for ESP32-C6 `riscv32imac`: a test entry calling
  `blooddemocore.ichor_palette` + `blooddemocore.ichor_frame` built successfully
  (`text 111420`, `data 8`, `bss 328`).
- S3 target link check not available with current riscv-port compiler
  (`unknown target CPU 'esp32s3'`); host tests cover S3 package wiring.
