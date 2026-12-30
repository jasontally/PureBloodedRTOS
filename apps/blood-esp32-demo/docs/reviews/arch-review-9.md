# Architecture review 9: Ichor Skimmer side-scroller (v14)

- Date: 2026-12-24
- Scope:
  - `blood/demo.blood`: game state words 616..647
    and 690..697, `surface_y`, `game_start/clear/jump/crash/respawn/update`,
    `update_scene` split (demo touch vs game jump), full-screen `draw_game`,
    `draw_bubble`, `draw_skimmer`, two game tests.
  - `blood/platform.blood`: long press starts game
    only from demo (`ui_step`), `app_info` 24/25 expose score/best, test wording.
  - `main/main.c`: frame log adds `score=`/`best=`.
  - `README.md`: v14 section, touch audit row,
    evidence list.
- Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`)
- Verdict: **Ship after fixing the two medium items below.** No blocker or high
  findings.
- Requirements verified:
  - Boot is the ambient demo; stationary long press starts the game.
  - Game: single tap anywhere jumps; ~10 s (700 frames) without a press reverts
    to demo; best score survives the session; long press in game does not exit.
  - Obstacles (ripple crest, bubble cluster, splash column) scroll; collision
    splashes, pauses 48 frames, updates best, respawns at the current speed tier.
  - Collectible motes add +10 with plink; score/best HUD, TAP TO JUMP, SPLASH.
- Validation:
  - `blood check .` ok; `blood lint .` 0 findings; `blood test .` 14/14 pass.
  - Clean firmware flashed: boot `mode=0 score=0 best=0`, ~67-70 fps,
    audio ~47% CPU, no panics.
  - Temporary auto-start/auto-jump build: game visible at 67 fps with skimmer,
    obstacles, motes, SCORE/BEST; idle revert logged `mode=0 score=0 best=97`;
    clean firmware reflashed afterwards. Evidence:
    `shots/blood_v14_ichor_skimmer.png`, `shots/blood_v14_ichor_skimmer.mp4`.
  - Double-draw `part`-less game path chosen after device showed the `part`
    argument branch in the large draw function reading wrong (score/top-half
    sprites absent, fixed by removing the parameter).

## Findings and resolution

- Medium 1 (`blood/demo.blood:3377,3472`, full game drawn in both halves): **Measured
  and recorded.** The double draw costs ~0.4 ms/frame: game 67 fps (~13.3 ms)
  vs ambient demo 67-70 fps (~12.9-13.3 ms). Kept because passing `part` to the
  large new draw functions triggered the Xtensa codegen branch issue; note added
  in README v14 implementation note.
- Medium 2 (`README.md:228`, stale "stationary long press = theme"): **Fixed.**
  Audit table row now describes demo taps/drag, long press = start Ichor Skimmer
  game, game tap = jump, ~10 s idle = back to demo.
- Low 1 (empty-slot sentinel `x == 0` can collide with a live obstacle/mote):
  **Fixed.** Scrolling obstacles and motes step past 0 (`if xm == 0 { -1 }`), so
  a live entity is never mistaken for an empty slot.
- Low 2 (long-press start also spawns a demo drip/ripple on press-down): **Accepted.**
  The demo interaction on touch-down is kept for responsiveness; the water
  effect reads as a start cue and is harmless.
- Low 3 (taps during crash pause dropped): **Documented.** Comment added in the
  crash branch; no jump buffer carries across the pause.
- Low 4 (collision used skimmer surface height, drawing used obstacle-x surface
  height): **Fixed.** Collision now compares the skimmer foot against the
  obstacle's own surface-anchored top (`obs_base - h`), matching the drawn dome.
- Info (missing tests for jump apex/buffer/speed ramp): **Fixed.** Added test
  `ichor skimmer jump apex, jump buffer and speed ramp` covering ramp 330→400+,
  apex ~73-76 px, clean landing, and a buffered tap firing on touchdown.
