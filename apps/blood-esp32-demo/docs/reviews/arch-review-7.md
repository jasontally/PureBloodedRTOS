# Architecture review 7: battery icon and ambient auto-dim (v12)

- Date: 2026-12-24
- Scope:
  - `blood/platform.blood`: `P_IDLE_TICKS=685`,
    `P_DIM_ACTIVE=686`, auto-dim/wake in `app_step`, `app_info` 20/21/22.
  - `blood/demo.blood`: `battery_percent`,
    `draw_battery_icon`, HUD call, battery-percent test.
  - `main/main.c`: frame log adds dim/idle/btn.
  - `README.md`: device capability/UI audit table.
- Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`)
- Validation supplied:
  - `blood check .`: `ok: check`; `blood lint .`: `ok: 0 lint findings`;
    `blood test .`: 9/9 pass.
  - Device clean flash: ~68-71 fps, audio cpu ~46%, no panics; frame logs show
    `dim=1 idle=600+ btn=0` while idle; camera crop YAVG 77.5 -> 67.7 after ~6 s.
  - Preview/device capture show battery icon left of HUD, inside round chord.

## Findings and resolution

- **Low** empty battery icon when `mv <= 1000` (no reading): fixed; `draw_hud` now draws
  the icon only when `mv > 1000`, matching the voltage text guard.
- **Low** auto-dim had no runnable check (AGENTS rule 8): fixed; pure `idle_step`
  returns `[new_idle, action]` (0 none, 1 dim, 2 wake) and test
  "ambient dim step engages once and wakes on activity" covers idle, dim at 420,
  stay-dimmed, wake on activity, and active-while-normal. `blood test` now 10/10.
- **Low** 1 px gap between battery icon and HUD text: shifted icon left to x=102
  (terminal x=115..116), leaving 2 px before the text at x≈119.
- **Info** duplicate `backlight_set(80)` in app_init and C bsp_display_init: removed
  the app_init call; C display init remains the single initial setter.
- **Info** auto-dim after ~6 s idle: documented in README audit table.
- Re-validation after fixes: check ok, lint 0, tests 10/10; clean firmware rebuilt and
  flashed; logs show `dim=1` after idle with `btn=0`; no panics.

**Final verdict: ship.**
