# Architecture review 24 — ESP32-S3 PHY i2c_bbpll_set port

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c.blood 1-445 (round 1), 1-468 (round 2, full); skill SKILL.md 1-216.

## Round 1 verdict: APPROVE WITH NOTES

- LOW test only covered success; fixed: fail_at(1) returns None path covered.
- LOW false branch did not verify reg5 untouched; fixed: set reg5=0x80, false branch asserts p161=0x80 and reg5=0x80; true branch asserts clear to 0.
- LOW `?? zeros` fallback masked None; fixed with explicit match Option.Some/None assert false. Added mock set_reg.

## Round 2 verdict: APPROVE WITH NOTES

- LOW None test covers first step only; later steps share same ?? return shape; accepted.
- LOW rw_probe real analog write has no unit test; pre-existing hardware-validated path; accepted.

Verified hand trace of true/false/failure paths, init2 29 writes, bias branches, write_reg_mask guards, mock read/write decode. Gate: check ok, 497 passed, 0 lint findings. S3 target hash unchanged a421c68f5e978bbbc479235550e5e987103c67b187a72cf922ff17ad19d83dc6 (bbpll unused by app). Full PHY calibration/init still unported.
