# Architecture review 85 — ESP32-S3 rf_init integration and USB BBPLL flag

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full); apps/PureBloodedDeviceVerifyS3/main.blood 30-50, 360-410; chips/esp32s3/phy_api.blood 1-64; chips/esp32s3/phy_param.blood 15-70; chips/esp32s3/phy_rf_init.blood 100-145.

## Verdict: APPROVE WITH NOTES

- Verified call chain: default PhyParam has p[0x2A6]=0; s3_phy_bbpll_en_usb sets it to 1; rf_init derives p2a6_is_zero=false and preserves BBPLL EN_USB; bounded delay and max_polls types match s3_phy_rf_init; RTC WDT armed before rf_init and disarmed after.
- Notes accepted: 100k WDT ticks did not fire during hardware rf_init (completed in 0.7s), and `rf_init=1` was observed on S3 hardware; no blocker/high/medium findings.
- No unchecked range; skill read to EOF.

Gate verified in isolated worktree: check ok, 556 passed, 0 lint findings. Hardware UART R log: `ack radio ... i2c_rw=1 phy_regs=15 init1=1 rf_init=1`.
