# Architecture review 137 — ESP32-S3 pbus_rx_dco_cal_1step and get_data_sat

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rom_reg.blood 131-141; chips/esp32s3/phy_rx_dc.blood 150-295; chips/esp32s3/phy_rx_dco_tests.blood 1-136 (EOF).

## Verdict: APPROVE WITH NOTES

- Verified get_data_sat clamp semantics, popcount/threshold/force index derivation, mode 1 and mode 0 measurement paths, residual adjust/fallback logic, magnitude zeroing, pbus0 clamp branch, success checks, DCO update/clamp, and final force-test sequence.
- Notes addressed: added comment that &31 mirrors Xtensa SAR low-5-bit shift; documented mode-1 tmpA stack zero behavior (confirmed ROM initializes a1+12..20 to zero); asserted mode0 out words; added failing-iteration test exercising nonzero residual update, clamp at 0, attempt limit, and flag=0. Helper definitions confirmed. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 641 passed, 0 lint findings.
