# Architecture review 84 — ESP32-S3 hw_freq and analog_cal ANA_CONFIG mocks

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_hw_freq.blood 335-375; chips/esp32s3/phy_analog_cal.blood 96-122.

## Verdict: APPROVE WITH NOTES

- Verified ANA_CONFIG branch ordering in read/write mocks for phy_hw_freq and phy_analog_cal.
- LOW notes accepted: these mocks do not assert the ANA_CONFIG value; core read-path test in phy_i2c.blood asserts the complement values directly.
- No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 555 passed, 0 lint findings.
