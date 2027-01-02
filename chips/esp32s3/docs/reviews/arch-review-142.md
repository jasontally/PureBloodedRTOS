# Architecture review 142 — ESP32-S3 rxiq_get_mis, rxiq_cover_mg_mp, rfcal_rxiq

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rx_dc.blood 645-768; chips/esp32s3/phy_rx_dco_tests.blood 406-448.

## Verdict: APPROVE WITH NOTES

- Verified get_mis signed shifts, 64-bit denominator/numerator math, zero-denom guard, quotient sign-extension and output bytes (hand-checked [53,198]); rfcal_rxiq C07C bit27/28 sequence and tone start/stop/output mapping.
- LOW notes fixed: disable estimator on both enable/get_mis failure returns; simplified 64-bit numerator shifts to direct signed i64 <<9 after validation. NOTE: denominator sum-of-squares is nonnegative so no i64::MIN/-1 case. Cover/rfcal numeric expectation [23,225] validated by host tests using reviewed rxiq_set_reg/iq_est helpers (reviewer did not read those bodies). No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 655 passed, 0 lint findings.
