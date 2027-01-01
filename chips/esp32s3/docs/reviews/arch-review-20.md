# Architecture review 20 — ESP32-S3 PHY I2C write/readback/restore probe

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c.blood 1-166 (full); apps/PureBloodedDeviceVerifyS3/main.blood 348-388; apps/PureBloodedDeviceVerifyS3/README.md 1-104 (full); skill SKILL.md 1-216.

## Round 1 verdict: CHANGES REQUESTED (medium)

- MEDIUM phy_i2c.blood:122-130 — rw_probe skipped restore on failure returns after first write. Fixed: writes probe value, records read Option, always attempts restore, records second read Option, returns wrote && restored && reads match; no early return after first write.

## Round 2 verdict: APPROVE WITH NOTES

- LOW phy_i2c.blood:3 — header line wrap. Fixed.
- LOW phy_i2c.blood:118-122 — doc must state probe briefly writes analog reg on hardware. Fixed: comment notes bit0 flip+restore real hardware side effect.
- NOTE block 0x67 reg 28 documented init register claim rests on libphy phy_i2c_init2 analysis; accepted.

Verified bit arithmetic, command words, CONF2, mask, data tests; UART/README match. Hardware final image SHA-256 a421c68f5e978bbbc479235550e5e987103c67b187a72cf922ff17ad19d83dc6: UART R `ack radio ok=1 powered=1 iso_off=1 clocks=1 bt_resets_off=1 pwc=0 iso=128 clk=4294764479 rst=0 mac=132:199:187:96:42:56 i2c=1 i2c_r=1 reg=0 i2c_rw=1`; write inverted bit0 readback matched and restore readback matched. Full gate: check ok, 496 tests passed, 0 lint findings. Full PHY calibration/init still unported.
