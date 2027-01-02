# Architecture review 131 — ESP32-S3 spur coef_cfg and set_chan_reg

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_spur.blood 160-214; chips/esp32s3/phy_rom_chan.blood 136-157; chips/esp32s3/phy_rom_spur_tests.blood 1-119; chips/esp32s3/phy_tx_pwctrl_tests.blood 524-548.

## Verdict: APPROVE WITH NOTES

- Verified step/limit mapping, arg4 tone0 branch/scaling/D014 bit13 clear, arg6 shift/top/bit test and tone1 branch/D018 clear, CC48 field update, set_chan_reg argument wiring, noise floor signed16, and txcap optional I2C behavior; test expected values consistent.
- LOW note on freq==0 guard: s3_phy_rom_chan_to_freq returns 0x96C for invalid/zero channels (never 0), so division is safe; implementation matches ROM/default channel behavior. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 624 passed, 0 lint findings.
