# Architecture review 138 — ESP32-S3 pbus_rx_dco_cal

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rx_dc.blood 296-420; chips/esp32s3/phy_rx_dco_tests.blood 160-211.

## Verdict: APPROVE WITH NOTES

- Verified both pass start codes/thresholds/loop counts, wi/wq writes and force-tests, dc_iq_est calls, early exit, residual corrections, coarse-table scaling, clamps, baseline update, and guard paths; test arithmetic hand-checked.
- Notes addressed: documented pass0 Q branch inherits +1 shift bump from I branch; confirmed s3_rom_pbus_rd shift for block 1 reg 2 is 18 so test register assumptions yield pop=3/pbus_hi=6; initialized baseline to first IQ sample before first correction matching ROM copy at 0x1bf. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 644 passed, 0 lint findings.
