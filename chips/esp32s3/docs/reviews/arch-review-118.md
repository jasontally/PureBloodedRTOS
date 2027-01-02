# Architecture review 118 — ESP32-S3 BT TX calibration init tests

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_tx_pwctrl_tests.blood 1-170 and 260-343; chips/esp32s3/phy_bt_init.blood 1-167.

## Verdict: APPROVE WITH NOTES

- Verified reg31=saved-reg30 quirk, final restore-failure state, cleanup ordering, visibility, and Blood syntax idioms.
- LOW notes accepted as future test-strength improvements: bounded-failure test does not count I2C writes to prove failure occurred after writes; skip check does not count accesses; reg28-clear failure needs no restore because nothing was written. pwrctrl_prep_mock body lies outside assigned range (it resets mock and seeds RF-PLL/SAR state). No required changes or blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 603 passed, 0 lint findings.
