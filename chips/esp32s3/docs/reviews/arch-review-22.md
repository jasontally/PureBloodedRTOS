# Architecture review 22 — ESP32-S3 PHY bias_reg_set port

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c.blood 1-371 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW phy_i2c.blood:199,202 — reg1 write result clarity. Fixed: both branches now use explicit `return s3_phy_i2c_write_reg(...)`.
- LOW phy_i2c.blood:359-370 — test had no failure path. Fixed: added fail_at=1 (false, count 1) and fail_at=2 (false, count 2) cases.
- INFO header did not mention bias_reg_set; doc comment on function covers it.

Verified values: enable=true reg0=252/reg1=127 when p20d true else 124; enable=false reg0=119/reg1=119; block 0x6A; fake MMIO branches. Gate: check ok, 497 passed, 0 lint findings. S3 target hash unchanged a421c68f5e978bbbc479235550e5e987103c67b187a72cf922ff17ad19d83dc6 (bias function not yet hardware-invoked).
