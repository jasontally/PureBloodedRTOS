# Architecture review 23 — ESP32-S3 PHY analog-I2C masked write primitive

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c.blood 1-404 (round 1) and 1-409 (round 2, full); skill SKILL.md 1-216.

## Round 1 verdict: CHANGES REQUESTED (medium)

- MEDIUM phy_i2c.blood:193-198 — write_reg_mask did not reject msb > 7 (e.g., msb=15, lsb=8) so field became empty and write silently wrote old value. Fixed: guard rejects msb > 7, msb < lsb, width >= 8.
- LOW value wider than field silently truncated. Fixed: reject value >= (1 << width).

## Round 2 verdict: APPROVE

No findings at blocker/high/medium/low. Verified guards short-circuit order, width 1..8, tests for (3,2,2)->0x08, (7,4,0xC) on 0x08->0xC8, inverted field reject, msb=9 reject, (15,8) reject, value=4 on 2-bit field reject, mock read path returning reg<<16. Documented mask_value 5-bit width ceiling accepted.

Gate: check ok, 497 tests passed, 0 lint findings. S3 target hash unchanged a421c68f5e978bbbc479235550e5e987103c67b187a72cf922ff17ad19d83dc6 (mask primitive unused by app; trailing init2 masked/0x62 writes still unported).
