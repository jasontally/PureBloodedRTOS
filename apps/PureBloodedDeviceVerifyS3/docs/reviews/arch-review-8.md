# Architecture review 8 — S3 ULP-RISC-V driver and self-test program

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/lp_core.blood 1-129; apps/PureBloodedDeviceVerifyS3/lp_core/main.blood 1-24; lp_core/lp_core.ld 1-54; lp_core/README.md 1-16; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- MEDIUM lp_core.ld:52 — vacuous ASSERT on aliased `__bss_end=0`. Fixed: `.vectors` placed in `.text`, `__lp_image_end` captured after `.data`, assert `__lp_image_end <= ORIGIN + 0x1F00`.
- LOW-MEDIUM lp_core.ld:50-51 — heap symbols inverted because `.bss` was placed after stack top. Fixed: zero-size heap `__blood_heap_start = __blood_heap_end = __stack_top`.
- MEDIUM lp_core/README.md:8-16 — required offset 0x10 `c.jal`→`c.nop` patch was missing from commands. Fixed: README now verifies 0d2c→0100 with xxd, applies with dd, and documents the TMPDIR/Homebrew paths.
- LOW lp_core.blood:124-129 — constant test was partly tautological and no image-bound test. Fixed: named bit-value assertions plus `lp_core_image_fits` boundary test.
- LOW README paths — documented host assumptions and TMPDIR substitution.

No open findings. Hardware final image: `board=s3 devices=31 touch_id=181 button=1 imu=0 amp_off=1 i2s48=1 screen=360x360`, `rtc=1 ...`, `psram=1 pages=128`, `battery mv=8301`, `lp_core=1 lp_counter=1288`, `mp3=1 pcm=46080`, `silent=1`; UART L repeated 3x `ack lp ok=1 counter=1278/1277/1279 us≈7.5ms`; 15 s capture 42 status replies; no panic/WDT/backtrace. Gate: check ok, 485 tests passed, 0 lint findings, esp32s3 build ok.
