# Architecture review 144 — ESP32-S3 set_rx_gain_cal_iq

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rx_dc.blood 830-955; chips/esp32s3/phy_rx_dco_tests.blood 462-488.

## Verdict: APPROVE WITH NOTES

- Verified loopback/clocks, C07C sequence, txiq signed fields, two-chunk inner level search, code/index adjustment and clamp, output storage, and wrapper cleanup.
- LOW note fixed: removed unused arg0/st parameters from private body. LOW test note addressed: failure test's C174 timeout occurs after loopback/clocks are enabled (DcCalMock supports loopback I2C), so the cleared clock-bit assertion verifies restoration; documented in review. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 658 passed, 0 lint findings.
