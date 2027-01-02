# Architecture review 143 — ESP32-S3 get_rfcal_rxiq_data

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rx_dc.blood 778-831; chips/esp32s3/phy_rx_dco_tests.blood 450-460.

## Verdict: APPROVE WITH NOTES

- Verified first-sample init, accepted-sample accumulation, count-4 rounded average, early near-equal average, None on rfcal failure, and clamp/pack expectation 1505.
- LOW dead return fixed with assert-false/unreachable guard after loop; duplicate sum/prev helper style note not correctness (kept explicit mirror of ROM branches). Expected value confirmed by host test via reviewed rfcal/cover helpers. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 656 passed, 0 lint findings.
