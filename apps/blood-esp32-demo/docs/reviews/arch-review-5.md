# Architecture review 5: branding fonts and quieter water mix (v10)

- Date: 2026-12-24
- Scope:
  - `blood/demo.blood`: brand alpha-mask constants
    (Anton 700 `BLOOD`, OpenMono Kinky 400 `language` / `ESP32 Demo`),
    `draw_alpha_mask` / `draw_brand`, HUD mode-label swap, and lower `dry`/`send`
    gains for drip/liquid layers.
  - `tools/build_blood.sh`: float rewriter now splits
    out LLVM string literals and `;` comments before rewriting decimal floats.
- Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`)
- Validation supplied:
  - `blood check .`: `ok: check`
  - `blood lint .`: `ok: 0 lint findings`
  - `blood test .`: 7/7 passed (after adding mask-size test)
  - Device: 68-71 fps, `audio synth=7366-7505us cpu=46-47%`, battery ~4.18 V,
    no panics; camera shows `BLOOD` / `language` / `ESP32 Demo`.
  - Offline 24 s audio v9 -> v10: mean -13.3 -> -13.6 dB, peak -1.3 -> -2.2 dB,
    600-2k -24.1 -> -25.5 dB, >2k -26.1 -> -28.1 dB.

## Findings and resolution

- **Low** `tools/build_blood.sh:38-56` (comments not handled by scanner): fixed;
  comment chunks are now preserved verbatim and skipped by float rewrites.
- **Low** `demo.blood:2064-2080` (no mask length guard): added test
  "brand masks match their declared dimensions" asserting all four mask array
  lengths equal W*H; `blood test` passes 7/7.
- **Info** mode label ghosting: confirmed absent in device captures; bottom half
  is redrawn each frame by render_bg_part part1 before draw_hud blends the mask.
- **Info** ~2.5 dB comment: verified against v9 values (flow 1.20->0.90, ripple
  0.62->0.46, micro 0.42->0.32, drip 1.45->1.15, touch 1.0->0.80 dry; similar
  send reductions); comment made neutral ("sit lower than v9").

## Reviewer checks passed

- Mask counts: TITLE_A 7020 (135x52), GLOW_A 9513 (151x63), SUB_A 806 (62x13),
  MODE_LABEL_A 1176 (98x12); all values 0..255; placements inside 360x360 and
  brand within rows 0..69.
- `draw_alpha_mask` bounds/index/gain math correct; alpha thresholds match
  `blend_px565`; gain 256 fits i32.
- Audio lower gains cannot clip beyond existing clamp/soft-clip; peak -2.2 dB.
- String scanner handles LLVM `\HH` escapes and attribute strings correctly.

**Final verdict: ship.**
