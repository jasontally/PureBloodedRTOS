# Architecture review 18: demo starts at volume 0

Reviewer: fresh Haiku 5.5 session (opencode-go/claude-haiku-5-5#low).

Scope: `blood/platform.blood` (`audio_codec_init` comment, `app_init`
`P_VOL_LEVEL = 0` and mute write, `volume_to_reg`/`volume_step` context) and
`docs/performance.md` startup-volume note.

Verdict: APPROVE WITH NOTES.

Findings resolved:
- Medium `blood/platform.blood:351`: comment claimed the init sequence wrote
  volume 0 while register 0x32 writes 0x72 (45%). Comment now states init sets
  45% and `app_init` then mutes.
- Low `blood/platform.blood:582-583` and `docs/performance.md:98-99`:
  "board init default 45%" reworded to `audio_codec_init` sets 45% and the
  device boots silent until the BOOT button/harness raises volume.

Tests: `blood test` 14/14 passed with the fork compiler and sealed std store.
No open blocker, high, or medium findings.
