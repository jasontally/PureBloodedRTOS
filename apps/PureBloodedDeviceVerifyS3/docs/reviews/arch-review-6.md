# Architecture review 6 — S3 PSRAM capability probe

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: main.blood 495-522; README.md full; psram.blood 1-140; skill SKILL.md 1-120.

## Verdict: APPROVE WITH NOTES

- LOW main.blood:506-507 — `pages=` printed requested count even when psram=0. Fixed: log `psram=1 pages=128` only on success, `psram=0` on failure.
- LOW psram.blood:82-85 — `psram_probe_mapped` doc did not say it tests only one word/page. Fixed: doc now states it proves only the first page is reachable, not full capacity.
- INFO psram.blood:91-94 — app cannot distinguish cold init from reused bootloader mapping; documented behavior, not a bug.

No open findings. Hardware final image: `board=s3 devices=31 touch_id=181 button=1 imu=0 amp_off=1 i2s48=1 screen=360x360`, `rtc=1 ...`, `psram=1 pages=128`, `battery mv=8313`, `mp3=1`, `silent=1`; 60 s port stable; 15 s capture 42 status replies; no panic/WDT/backtrace. Gate: check ok, 483 tests passed, 0 lint findings, esp32s3 build ok.
