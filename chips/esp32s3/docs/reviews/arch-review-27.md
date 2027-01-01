# Architecture review 27 — ESP32-S3 PHY ram_i2c_master_reset

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two parallel chunks (A lines 1-300, B lines 300-589).

Files read: chips/esp32s3/phy_i2c.blood 1-589; skill SKILL.md 1-216 (chunk A) / 1-200 (chunk B).

## Verdict: APPROVE WITH NOTES

- LOW chunk A: reset write lacked reg_fence. Fixed: added `soc.reg_fence()` after each reset write and named constant `S3_PHY_I2C_RESET_CMD=0x04000000` (also chunk B raw-literal note fixed).
- INFO: timeout on master 0 still attempts master 1; matches both-masters reset contract. Accepted.
- INFO: disassembly source claim not independently rechecked by reviewer; derived from libphy phy_basic.o ram_i2c_master_reset.
- Both chunks verified addresses/bit/command/needs clause and mock busy/reset/write-count tests.

Verified tests: both busy -> true, 2 writes; after reset none busy -> true, 0 writes. Gate: check ok, 497 passed, 0 lint findings. S3 target hash unchanged a421c68f5e978bbbc479235550e5e987103c67b187a72cf922ff17ad19d83dc6 (unused by app).
