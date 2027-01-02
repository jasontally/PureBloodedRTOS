# Architecture review 115 — ESP32-S3 TX power-control calibration and get_power_db offset

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_tx_pwctrl.blood 1-212 (full); chips/esp32s3/phy_rom_reg.blood 90-115; chips/esp32s3/phy_pwdet.blood 130-173; chips/esp32s3/phy_tx_cal.blood 65-95; chips/esp32s3/phy_pwdet_tests.blood 209-250.

## Verdict: APPROVE WITH NOTES

- Verified get_power_db offset addition/sext16 and tests (0->84, 224->308), meas_tone_pwr_db passing arg4 and offset-32 average delta (42->58), rfcal_pwrctrl bounded loop and E040 bit18 clear, output clamp, tx_pwctrl_init_cal constants/range/correction, tx_pwctrl_init failure cleanup, and set_txcap_reg group selection.
- LOW notes accepted: set_txcap_reg doc wording vs returning reg2 write status; helper argument order checked by parent (s3_phy_i2c_write_reg_mask(block, reg, msb, lsb, value, max_polls), so (0x6B,1,3,0,sel0&0xF) writes reg1 bits3:0). No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 599 passed, 0 lint findings.
