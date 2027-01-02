# Architecture review 139 — ESP32-S3 ROM calibration helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rom_pbus.blood 52-84 and 288-297; chips/esp32s3/phy_rom_reg.blood 92-152; chips/esp32s3/phy_rom_cal_helpers_tests.blood 1-92.

## Verdict: APPROVE WITH NOTES

- Verified pbus_set_rxgain bit packing, CCA masks, set_loopback_gain force_test arguments, rx_gain_force field behavior and test values, and pow_usr wrapping loop.
- LOW notes addressed: corrected doc to bits0..2; renamed pow_usr test; added mocked set_loopback_gain test asserting final C104=0x000100C4; confirmed pbus_set_rxgain expected 0xE080 against force_test clear-bit1 behavior. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 648 passed, 0 lint findings.
