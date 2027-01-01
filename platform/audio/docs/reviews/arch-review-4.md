# Architecture review 4 — MP3 decoder u32 output path for PSRAM

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: platform/audio/mp3_pcm.blood 500-651; apps/PureBloodedDeviceVerify/sweep_mp3.blood 1035-1047; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- MEDIUM sweep_mp3.blood:1038 — `?? return` made the test pass silently if decode returned None. Fixed: explicit match with `assert false` in the None arm.
- LOW mp3_pcm.blood:609-610 — word mode can leave partial output when a later frame fails and None is returned; doc did not state this. Fixed: doc now states output contents are undefined after None.
- Checked: per-sample bound check before write; zero-extend/pack and `to_u16().to_i16()` round-trip; Vec push/growth behavior preserved for existing callers; dummy arguments unused in the inactive mode; empty-stream and reservoir behavior unchanged; undersized-slice test checks None.

No open findings. Host gate: check ok, 484 tests passed (includes new u32-output test), 0 lint findings. Hardware S3 boot `mp3=1 pcm=46080`; tone `ok=1 silent_restored=1 source=mp3`.
