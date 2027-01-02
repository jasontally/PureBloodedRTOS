# Architecture review 113 — ESP32-S3 rfcal_txiq/txiq_cal_init tests

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_txiq_tests.blood 1-203 (full); chips/esp32s3/phy_tx_cal.blood 269-387 (code under test).

## Verdict: APPROVE WITH NOTES

- Verified test mock E050 ready-bit/E004-E000 command handling, failure cleanup assertions, bit14 set only after both passes, skip path, and cleanup ordering.
- LOW notes accepted with test refinements: mode1 stored-value assertion at a4_off 0x182 was already present; added input DCO preservation assert at 0x180; clarified deliberate zero cover result comment; renamed timeout test to bounded PWDET failure. Zero-result coverage remains a test-strength note only. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 593 passed, 0 lint findings.
