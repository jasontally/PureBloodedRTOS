# Architecture review 4: touch split and fluid visuals (v9)

- Date: 2026-12-24
- Scope:
  - `blood/demo.blood` (visual fluid sim, pool shader, touch
    routing, drips/splashes/rings, audio ripple trigger and sync)
  - `blood/platform.blood` (UI long-press mode toggle, app
    state base 4544)
  - `main/main.c` (VIS_WORDS 4608, 8-word audio snapshot)
  - `tools/preview.c` (VIS_WORDS 4608)
  - `tools/build_blood.sh` (float-rewrite regex excludes `%`
    so generated SSA names like `%.4403` are not rewritten as float literals)
- Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`)
- Validation supplied:
  - `blood check .`: `ok: check`
  - `blood lint .`: `ok: 0 lint findings`
  - `blood test .`: 6/6 passed
  - Device: 68-71 fps, render ~12.5 ms, audio `synth=7498us cpu=46.9%`, battery ~4.18 V,
    no panics. Scripted touch injection logged above-waterline (120,110) and below-waterline
    (180,260) taps with mode staying 0; clean firmware reflashed.

## Findings and resolution

- **Medium** `blood/platform.blood:57-80` (long press could fire during a drag): fixed.
  `P_UI_DRAGGED` (shared state word 674) is cleared on touch down, set on any >30 px
  re-anchor, and blocks long-press mode toggle; `P_UI_TICKS` is also reset on re-anchor.
  Test extended: drag >30 px, pause 50 ticks, release -> no mode toggle.
- **Low** magic `vis[665]` in `sync_audio`: `P_UI_TOUCHSEQ` is now `pub` and used by
  `demo.blood` directly; `P_UI_DRAGGED` is also shared in the UI block.
- **Low** stale "7 UI inputs" comment in `main/main.c`: corrected to 8.
- **Info** multiple `P_RIPPLE_EVENT` increments between audio snapshots merge into one
  trigger; acceptable trade-off for audible output, recorded here.
- Reviewer checks passed: `VIS_WORDS=4608`/`ST_WORDS=4544`/`APP_BASE=4544` align;
  L field ends at `L_OFF + 1152 = 4544`; bilinear sampler max index 1103 < 1151;
  audio slot 7 matches `A_VIS_RIPPLE` and the 8-word main snapshot; float-rewrite regex
  lookbehind excludes `%` and does not alter LUT floats.
- Re-validation after fixes: `blood check` ok, `blood lint` 0, `blood test` 6/6 pass;
  device reflashed with clean firmware: ~68-71 fps, `audio synth=7482-7569us cpu=46.7-47.4%`,
  battery ~4.18 V, no panics.

**Final verdict: ship.**
