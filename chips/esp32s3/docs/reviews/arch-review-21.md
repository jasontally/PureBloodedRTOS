# Architecture review 21 — ESP32-S3 PHY phy_i2c_init2 first stage (block 0x67)

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c.blood 1-242 (round 1) and 1-341 (round 2, full); skill SKILL.md 1-216.

## Round 1 verdict: APPROVE WITH NOTES (medium)

- MEDIUM phy_i2c.blood:184 — reg56=255 value lacked source. Fixed: doc cites libphy disassembly 0x21c fixed write after field writes.
- MEDIUM phy_i2c.blood:154-185 — no runnable check for ordering/early-exit. Fixed: added PhyI2cMock service/layer recording commands/regs and tests covering all 29 writes/values plus early-exit at write 2.
- LOW comment u8-wrapped clarified to 16-bit; blank lines removed.

## Round 2 verdict: APPROVE WITH NOTES

- LOW phy_i2c.blood:335 — test comment said third write timeout; actual is second write's completion wait. Fixed.
- LOW phy_i2c.blood:118-119 — extra blank line. Fixed.
- NOTE s3_phy_i2c_mask_value — width multiple of 32 yields empty field; documented ceiling (8-bit fields only).

Verified sequence order, reg29 formula, fields, mock behavior. Gate: check ok, 497 tests passed, 0 lint findings. S3 target hash unchanged a421c68f5e978bbbc479235550e5e987103c67b187a72cf922ff17ad19d83dc6 (init2 block67 stage not yet called by app). Full PHY calibration/init and trailing masked/0x62 writes still unported.
