# Architecture review 62 — ESP32-S3 phy_get_i2c_data and TSENS helpers

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), chunks for phy_i2c (1-420, 421-816) and phy_tsens (full), plus fix re-review.

Files read: chips/esp32s3/phy_i2c.blood 1-818; chips/esp32s3/phy_tsens.blood 1-104; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- phy_i2c.blood chunk A: APPROVE WITH NOTES. Verified table values and conditional bytes, get8/set8 ordering. LOW duplicate 20-byte table removed: s3_phy_get_i2c_data now loops over s3_phy_i2c_data.
- phy_i2c.blood chunk B: APPROVE WITH NOTES. Verified test table/p20d=1 variant; full 20-byte p20d=1 asserts added.
- phy_tsens.blood: APPROVE WITH NOTES. Verified set_tsens_power mask and tsens_read_init_new RMW sequence/constants; LOW false preserve-bits test added.
- Fix re-review: APPROVE WITH NOTES. Verified canonical table reuse, signatures, full 20-byte tests, preserve test. LOW half-open doc range fixed to [189..208]. No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 533 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
