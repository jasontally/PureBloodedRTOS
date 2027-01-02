# Architecture review 117 — ESP32-S3 BT TX calibration init wrappers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_bt_init.blood 1-167 (full); chips/esp32s3/phy_rom_reg.blood 105-126.

## Verdict: APPROVE WITH NOTES

- Verified skip bits 0x1000/0x800/0x8000, ROM bt index/bb mappings, 0x204 high-nibble gate, DCO pointer 0x182+8*idx, txiq arguments (0,0x182,0x180,32,sext8(0xD8),mode1), bounded cleanup paths restoring work mode and I2C, and intentional reg31=saved-reg30 restore.
- LOW notes accepted: doc span corrected to [0x18A..0x19A); bit11 is set only on rfcal success as documented bounded behavior (libphy is void and has no failure path); txcal_debuge_mode is void; final I2C restore failure returns false before setting bit15. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 603 passed, 0 lint findings.
