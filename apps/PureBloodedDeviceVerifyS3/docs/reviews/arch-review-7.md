# Architecture review 7 — PSRAM-backed MP3 decode and tone playback on S3

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: main.blood 1-20, 125-240, 305-330, 420-460, 520-600; linker.ld 1-33; README.md 1-74; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW main.blood:220-231 — `restored` defaulted true when tone was skipped (audio unavailable or pcm_samples == 0). Fixed: defaults false and only reports the real restore result after run_tone.
- NOTE main.blood:433-435 vs 526-527 — PSRAM was initialized twice (main + verify_task). Fixed: verify_task now only checks `psram_has_mapping()` and probes the existing mapping, no second init; boot still logs `psram=1 pages=128`.
- NOTE main.blood:441 — spawn fifth arg outside review range; verified against spawn signature by the build and hardware boot.
- Checked: PCM buffer bounds (510 stereo frames -> 1020 i16 entries, max index 1019; reads below 46080 samples); mute/volume-0/amp-off restore on every path; boot decode runs before purebloodedrtos.start on the 64 KiB main stack; linker ASSERT guards .bss against stack; DMA window/rodata boundary; pcm_samples.u32 conversion lossless (46080); README transcript matches code.

No open findings. Hardware final image: `board=s3 devices=31 touch_id=181 button=1 imu=0 amp_off=1 i2s48=1 screen=360x360`, `rtc=1 year=2027 month=1 day=1 hour=12 min=34 sec=56`, `psram=1 pages=128`, `battery mv=8313`, `mp3=1 pcm=46080`, `silent=1`; `P 265 78` -> `tone runs=1 ok=1 silent_restored=1 source=mp3 backend=s3-es8311`; 60 s port stable; 15 s capture 42 status replies; no panic/WDT/backtrace. Gate: check ok, 484 tests passed, 0 lint findings, esp32s3 build ok.
