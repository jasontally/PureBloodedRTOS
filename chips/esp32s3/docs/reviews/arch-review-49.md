# Architecture review 49 — ESP32-S3 get_rf_freq_init and phy_param16

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), chunks A/B + chunk A re-review.

Files read: chips/esp32s3/phy_hw_freq.blood 1-441 (chunks 1-230, 231-441); chips/esp32s3/phy_param.blood 1-138 (full); chips/esp32s3/phy_freq.blood 36-66; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

Chunk A first review INCOMPLETE only because s3_phy_wr_rf_freq_mem return type was outside range; re-review with phy_freq.blood:46 confirmed void -> bare call correct. All steps matched spec: early return flag bit5, cap200, reg2 bit7/field6 bits3:0, 0x985/0x960/0x9A0 tuning, signed cap diff, 85-entry saturation/interpolation/word packing, wr_rf_freq_mem, flag set and E2 clear.
Chunk B APPROVE WITH NOTES: phy_param get16/set16 follow pattern; tests mock-only; low mock consistency gaps accepted (plain-write pending, unknown-block mapping, set/get bounds) since current tests use valid blocks/addresses only.
Note chunk A: hw_freq_no_delay note; used by new test in chunk B.

Gate verified in isolated worktree at HEAD+this change: check ok, 519 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
