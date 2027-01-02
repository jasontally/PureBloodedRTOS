# Architecture review 114 — ESP32-S3 txdc_cal_init

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_tx_dc.blood 112-154 (full new function to EOF); chips/esp32s3/phy_tx_dc_tests.blood 1-180 (full).

## Verdict: APPROVE WITH NOTES

- Verified txdc_cal_init sequence: debug mode, xpd_tx_on(arg3,arg4), optional flag force-test from pbus_rd(1,1)|2, five index-to-gain rows with txdc_cal_v70 into 40 bytes, xpd_rx_on(0) with intentionally ignored result, work-mode restore, and bounded failure cleanup returning false.
- LOW notes accepted as test-strength/documentation suggestions: doc comment could explicitly state xpd_rx_on result is ignored; tests check output rows and work-mode state but do not log force_test gain values or flag-path force-test write; failure test does not pin the failing step. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 595 passed, 0 lint findings.
