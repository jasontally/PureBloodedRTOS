# Architecture review 147 — ESP32-S3 ROM TSENS helpers and phy_2448m_spur_pwr

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) plus re-review of medium/low fixes.

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_tsens.blood 42-123, 208-220; chips/esp32s3/phy_rx_dc.blood 958-1015; chips/esp32s3/phy_rx_dco_tests.blood 569-625.

## Verdict: APPROVE WITH NOTES (after MEDIUM resolution)

- Verified tsens tables/code_to_temp clamp/temp_read bit22 path and dac_cal bounds; verified 2448m_spur_pwr sequence, update/exit rules, and p field stores; tests hand-checked.
- MEDIUM failure cleanup fixed: loop uses ok flag, always stops tone and restores gain (0,54) after loop failures, returns false before p stores; u64 wrapping square sum; `_flag` naming; unsigned exit compare documented. Tsens idx>=5 defaults (lo=10, hi=55) confirmed from ROM disassembly. Added failure-path test asserting cleanup leaves p[0x2D7]/[0x2D8] unchanged. No blocker/high/medium findings remain.

Gate verified in isolated worktree: check ok, 669 passed, 0 lint findings.
