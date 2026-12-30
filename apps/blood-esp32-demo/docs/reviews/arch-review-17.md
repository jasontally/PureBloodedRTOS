# Architecture review 17 — render_water column walk and clamp-free blend path

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session, given
`/Users/jtally/.blood/default/share/skill/SKILL.md` lines 1-219).

## Verdict: APPROVE WITH NOTES

Files/ranges read:
- `blood/demo.blood`: diff hunks at 1453-1490, 3397-3520; constants
  724-729, `clamp_i32` at 1391, `blend_px565` callers 2238-3050,
  `frame_impl` guard/call 3572-3624
- `docs/performance.md`: diff

Findings and resolution:
- Medium (latent) `demo.blood:1468`: the `a <= 256` test also matches negative
  `a`. The old top guard `if a <= 0 { return }` already returns for negative
  values, but the condition was tightened to `if a > 0 && a <= 256` so the
  clamp-free path is self-contained.
- Low `demo.blood`: renamed `reflx`/`refly` to `rdx`/`rdy` (the values are
  already relative to the eclipse center because `MOON_X = 180`).
- Info: reviewer verified the arithmetic equivalence of `render_water`
  (py/row0/qy/nphase/dith_row progressions, `dd`/guard, hash placement,
  reflection terms, write offsets, and max write 64799 under
  `fb.len() >= 64800`).
- Info: reviewer verified that for `0 < a <= 256`, interpolation stays within
  the endpoint channel ranges, so the removed clamps were no-ops; `a > 256`
  keeps the clamped path.

Gate after edits: test picked=16 executed=6 passed=16 failed=0 refused=0
cached=10; check ok; lint 0 findings; esp32s3 build ok. Image sha256
`18d230dabce4492ff42669c30e9e21302ff6c3fe663dbcfc9f31bccead7c7463`
(313344 bytes), unchanged by the guard/name edits.

Hardware clean unmuted measurements before commit: FPS 49.4 at f60, 47.1 at
f120, 42.8 at f180; total 20.2-24.8 ms; frame hashes matched committed values
through f360. Silent A/B: render_water column walk saved about 0.8-1.3 ms and
the blend clamp-free path about 0.2-0.4 ms. HUD row-buffer and constant-color
HUD experiments regressed/neutral and were reverted; dropping `draw_hud`
saved about 2 ms, showing HUD cost is blend arithmetic.
