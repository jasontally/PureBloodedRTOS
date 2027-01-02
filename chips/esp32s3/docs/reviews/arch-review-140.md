# Architecture review 140 — ESP32-S3 set_rx_gain_cal_dc

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rx_dc.blood 425-572 (initial) and 430-599 (re-review, EOF); chips/esp32s3/phy_rx_dco_tests.blood 213-362 and 329-376 (EOF).

## Verdict: APPROVE WITH NOTES (after MEDIUM resolution)

- Verified channel/middle/inner loops, clock/I2C mode handling, channel-2 ana stepping, gain formulas, force-test operands, 1step calls, packed DCO writes into p+0x290/0x248/0x210, flag propagation, sort/write-back, and mode-1 bit restore.
- MEDIUM cleanup finding fixed: public wrapper always restores I2C bit2 (if cleared), disables clocks, and fences on every structured return from body; failure-path test confirms short-table failure restores bit2 and clock bits. LOW notes fixed: exact packed value assertions and documented inner>=5 fail-closed guard. Remaining note: traps skip cleanup, consistent with Blood defer semantics and treated as fatal firmware fault. No blocker/high/medium findings remain.

Gate verified in isolated worktree: check ok, 651 passed, 0 lint findings.
