# Architecture review 83 — ESP32-S3 read-mask table and PHY mock recognition

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c_init.blood 1-70, 125-190; chips/esp32s3/phy_rfpll.blood 240-300; chips/esp32s3/phy_sar.blood 120-175.

## Verdict: APPROVE WITH NOTES

- Verified S3_PHY_I2C_READ_MASKS matches ROM table for blocks 0x61..0x6d including zero at index 11; range helper wraps/masks and returns 0 outside range.
- Verified mocks accept ANA_CONFIG reads (0) and writes (ignored) in phy_i2c_init, phy_rfpll, phy_sar.
- No blocker/high/medium findings; low notes are pre-existing mock detail outside scope.

Gate verified in isolated worktree: check ok, 555 passed, 0 lint findings.
