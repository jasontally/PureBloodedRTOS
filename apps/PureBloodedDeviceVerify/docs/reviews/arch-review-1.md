# Architecture review 1: verification image first milestone

Reviewers: fresh Haiku 5.5 sessions (opencode-go/claude-haiku-5-5#low):
- `font.blood`, `render.blood`: APPROVE WITH NOTES.
- `verify.blood`: APPROVE WITH NOTES.
- `main.blood`, `package.blood`, `README.md`: APPROVE WITH NOTES.
- Final post-review fixes with exact fork toolchain env: APPROVE WITH NOTES
  (gate met: test 6/6 exit 0, check ok exit 0, lint 0 exit 0).
- One intermediate re-review reported CHANGES REQUESTED only because it ran
  the default installed `blood` without the fork std store; rerun with
  `$T/blood-dev` + `BLOOD_STD_STORE=$T/stdstore26-riscv` passed and approved.

Files read:
- `font.blood` 1-78, `render.blood` 1-294 (full files by first reviewer;
  final reviewer read `render.blood` 1-298 full and `font.blood` 1-10).
- `verify.blood` 1-468 full (state-machine reviewer); final reviewer read
  changed regions 250-473.
- `main.blood` 1-237 full, `package.blood` 1-15, `README.md` 1-25; final
  reviewer read `main.blood` 55-125 and `verify.blood` 250-473.

Findings resolved:
- Medium `main.blood`: tone log no longer hard-codes `silent=1`; `run_tone`
  returns `(ok, restored)` measured from amp off, volume 0, mute on, and
  dispatch logs `silent_restored`.
- Medium `verify.blood`: registration squared distance saturates to
  `u32::MAX` before `isqrt` to prevent truncation wrap; large-offset test added.
- Low `verify.blood`: `TONE_TABLE` made private; raw mic metrics retained when
  `mic_ok` is false; dx/dy widened to i64 before subtraction.
- Low `render.blood`: zero digit index fixed; negative coordinate guards for
  targets/labels; BACK color named constant.
- Lint: removed unused `glyph_pixel`, wired `glyph_row`, removed large `Copy`
  derives from `State` and `VerifyLayout`.
- Environment: gates use `$T/blood-dev` with fork std store, not plain `blood`.

Gates: `blood-dev test` 6/6, `check` ok, `lint` 0.

Hardware (ESP32-C6): silent boot self-test passed: `=== DEVICE VERIFY ===`,
`screen=368x448`, `mic runs=1 ... ok=1`, `touch_sim runs=1 hits=2 ok=1`,
`sim_mic ... ok=1`, `sim_touch hits=2 ok=1`, `silent=1`, no panic/WDT.
User-assisted tone/mic/registration capture was started; no taps were logged
during the 180 s window, so audible tone and manual registration remain to be
exercised by the user.
