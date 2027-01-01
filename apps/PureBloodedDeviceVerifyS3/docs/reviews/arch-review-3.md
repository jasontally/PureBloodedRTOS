# Architecture review 3 — board device scan and IMU motion probe

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: main.blood 15-60, 140-190, 245-270, 390-425; README.md full; skill SKILL.md.

## Round 1: INCOMPLETE

- Reviewer range ended before `.MotionOpen` arm. Provided main.blood:245-270; confirmed arm logs `motion ok=0 backend=absent-imu` (or `unsupported-imu` if 0x6B responds).
- README still listed motion as not ported and old boot sample. Fixed: README shows `devices=31 imu=0` boot sample, motion probe paragraph, not-yet-ported list excludes motion.

## Round 2: APPROVE WITH NOTES

- INFO main.blood:17-26 — `motion_probe` maps I2C errors to absent. Accepted for a board with no IMU; tri-state is the upgrade path if a sensor driver is added.
- INFO README RTC sample consistent; K evidence from hardware summary.

No blocker/high/medium/low findings open.

Hardware: `board=s3 devices=31 imu=0 amp_off=1 i2s48=1 screen=360x360`, `rtc=1 ...`, `silent=1`; P 180 195 -> `motion ok=0 backend=absent-imu`; 60 s port stable; 15 s capture 32 statuses, no panic/WDT/backtrace. Gate: check ok, 483 tests passed, 0 lint findings, esp32s3 build ok.
