# Architecture review 18 — S3 board ES7210 and full-duplex audio

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`), chunk A.

Files read: bsp/components/es7210/package.blood, es7210/lib.blood, waveshare_esp32s3_touch_lcd_1_85c audio.blood, lib.blood, package.blood, docs/interface.md 55-110, platform/drivers/i2s.blood 1-731, skill SKILL.md.

## Verdict: APPROVE WITH NOTES

- MEDIUM platform/drivers/i2s.blood:605 — read REG_TX_CONF before enabling I2S clock. Fixed: clock enable moved before the read.
- MEDIUM platform/drivers/i2s.blood:605-611 — `REG_TX_CONF != 0` is nonzero at reset (bit 12). Fixed: reset is skipped only when `TX_CONF.START` is set by configure_tx.
- LOW bsp/boards/waveshare_esp32s3_touch_lcd_1_85c/audio.blood:49-50 — capture limit comment said 4092 samples. Fixed: 2046 samples (4092 bytes).
- NOTE audio.blood:78,90 — volume/gain clamping is owned by es8311 component; confirmed.
- NOTE audio.blood:30 — board Audio.init enables amplifier per existing board contract; DeviceVerify S3 turns it off before drawing and aborts if that fails.

No blocker, high, medium, or open findings after fixes.
