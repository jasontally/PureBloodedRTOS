# Architecture review 15 — rendering/profile optimizations and interface audit

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh review subagents, small
chunks; one follow-up confirmation).

## Verdicts

1. `blood/demo.blood` 1440-2500 (simulation, masks, blend): APPROVE WITH NOTES.
   Low: `palette_impl` body length check is redundant under its new `requires`.
2. `blood/demo.blood` 2500-3150 (background cache, drawing helpers, HUD):
   APPROVE WITH NOTES. Medium: `&8191` masks wrap silently if offsets grow;
   addressed by the `ST_WORDS` guard comment at `demo.blood:718-720`. Low:
   line-buffer path is a structural change covered by unchanged hardware
   hashes; `save_bg_rows`/`restore_bg_rows` documented callers only pass 70/180.
3. `blood/demo.blood` 3150-3710 (`render_water`, frame): CHANGES REQUESTED.
   High: line-buffer bulk copy at `y2 >= 50` could overwrite skipped cells
   above the wave crest (`sy` reaches 204; `y2=50` has `py1=203`, stale `line`
   content). Fixed by changing both thresholds to `y2 >= 51` and adding the
   comment; rows 48..50 keep direct writes preserving background.
4. `blood/platform.blood`, `blood/memory.blood`, `blood/firmware.blood`:
   APPROVE WITH NOTES. Low: startup `codec_write` return discarded (consistent
   with other best-effort init writes; `volume_step` checks it). Low: `bg_buf`
   close follows the existing ForeignBuf slice pattern.
5. `blood/package.blood`, `blood/package.lock`, `docs/performance.md`:
   CHANGES REQUESTED. Medium: doc said `VIS_WORDS=8192`; corrected to
   `APP_WORDS=VIS_WORDS=8256` with `ST_WORDS=8192` and `APP_BASE=8192`.
   Pins and lock verified: Platform `102a0fe` (drivers/runtime/soc/boot), BSP
   `8fbfe26`, ESP32-S3 `50c5607`, RTOS `ca4b70b`; 12 locked deps, no stale pins.
6. Review-fix patch (threshold 51, comments, doc): APPROVE WITH NOTES. Threshold
   math verified: `H` clamp ±1400 gives `sy` 193..204; `y2=51` has `py1=207`,
   so no cell is skipped. Medium: stale y2 50/51 sentence in the doc; fixed and
   confirmed by follow-up: APPROVE.

## Files/ranges read

- `blood-esp32-demo/blood/demo.blood`: 1-1500/700-739, 1440-3719, 4298-4615
  (selected), full diff hunks.
- `blood-esp32-demo/blood/platform.blood`: 340-399, 549-660, 800-824, full diff.
- `blood-esp32-demo/blood/firmware.blood`: 1-95, 400-520, full diff.
- `blood-esp32-demo/blood/memory.blood`: 1-103, full.
- `blood-esp32-demo/blood/package.blood` + `package.lock`, `docs/performance.md`.
- `PureBloodedPlatform/drivers/adc.blood` 1-201 and `drivers/docs/reviews/arch-review-14.md`.
- Skill file `/Users/jtally/.blood/default/share/skill/SKILL.md` 1-219.

## Dependency pin commits

- PureBloodedPlatform `102a0fe`: drivers ADC clock-gate fix; reviewed in
  `PureBloodedPlatform/drivers/docs/reviews/arch-review-14.md`, pushed.
- PureBloodedBSP `8fbfe26`: manifest/lock pin sync to `102a0fe`, no code change,
  pushed.
- PureBloodedESP32S3 `50c5607`: manifest/lock pin sync to `102a0fe`, no code
  change, pushed.

## Validation

- `blood check`: ok.
- `blood lint`: 0 findings.
- `blood test`: 16/16 pass.
- Target build: esp32s3 --opt=s, image 310896 bytes.
- Hardware: 60 s port gate with no serial reader passed (no drop/re-enumeration);
  15 s serial capture showed 1 boot, frames, audio ok, `bat=8277`, no panic/WDT.
  Frame hashes at f=60/120/180 match baseline 18217/58251/12469; f=240+ run
  included a touch event, so later values are not directly comparable.
- No blocker or high finding ships open. Medium findings were fixed and
  re-reviewed (threshold fix: APPROVE WITH NOTES; doc sentence: APPROVE).
