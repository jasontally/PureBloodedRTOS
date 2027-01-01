# Architecture review 17 — ESP32-S3 PHY analog-I2C read probe

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c.blood 1-110 (full); apps/PureBloodedDeviceVerifyS3/main.blood 348-384; apps/PureBloodedDeviceVerifyS3/README.md 1-102 (full); skill SKILL.md 1-216.

## Round 1 verdict: APPROVE WITH NOTES (medium)

- MEDIUM phy_i2c.blood:95-101 — rw probe wrote analog block 0x6B reg 0 without proving write side effects harmless; keep out of shipped image. Fixed: removed rw probe and write_reg; R now only calls read-only probe (block 0x6B reg 0) and logs `i2c_r=1 reg=<value>`.
- LOW header/comment wording and readReg_org name fixed.
- LOW busy-only wait status and CONF2 RMW per access documented as accepted ceilings.

## Round 2 verdict: APPROVE WITH NOTES

All ranges read in full. Fixes verified; write path gone; read path writes no analog register; config constants/tests checked; UART/README format matches.

- LOW README.md:22 — sample R line omitted `i2c=1 i2c_r=1 reg=0`. Fixed.

No blocker/high/medium findings. Hardware final image SHA-256 b295337975bebfd1158d55536fafc3d61f2657e748f0312b90c0a9df802b771d: UART R `ack radio ok=1 powered=1 iso_off=1 clocks=1 bt_resets_off=1 pwc=0 iso=128 clk=4294764479 rst=0 mac=132:199:187:96:42:56 i2c=1 i2c_r=1 reg=0`. Gate: check ok, 495 tests passed, 0 lint findings. Full PHY calibration/init still unported.
