# Architecture review 11: adaptive detail capability profile

Fresh Haiku 5.5 reviewers (`opencode-go/claude-haiku-5-5#low`):
- First pass: CHANGES REQUESTED (medium: Low-detail gating only covered
  init/ring loops, so per-frame drip/splash/mote work stayed full).
- Re-review after switching all runtime particle loops to `pool_count`:
  APPROVE WITH NOTES (no findings; one low note on repeated level read,
  negligible).

Changes:
- New `core/quality.blood`: `Capabilities` profile, `Detail` enum
  (`High`/`Medium`/`Low`), `detail_for`, `apply_capabilities`, `detail_level`,
  `pool_count`, `P_DETAIL = 698` (verified free; game uses 690-697).
- `core/demo.blood`: all 14 runtime loops for motes/drips/rings/splashes
  (init, spawn, update, draw) use `pool_count(st, COUNT)`; Low halves pools,
  High/Medium keep full counts so S3 behavior is unchanged. Test loops keep
  full counts.
- `blood/platform.blood`: `s3_capabilities()` (360x360, 240 MHz, dual-core,
  PSRAM, FPU, SIMD) applied in `app_init` before `init_scene` seeds objects.

Evidence:
- Workspace `blood-dev test --frozen`: 16/16 passed.
- `blood-dev check`: ok; `blood-dev lint`: 0 findings.
- ESP32-C6 `riscv32imac` cross-compile of coretest applying the C6 profile
  and calling `ichor_palette`/`ichor_frame`: built (text 112140, data 8,
  bss 328).
