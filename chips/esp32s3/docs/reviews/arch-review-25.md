# Architecture review 25 — ESP32-S3 PHY phy_i2c_init2 complete port

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two parallel chunks (A lines 1-250, B lines 250-505).

Files read: chips/esp32s3/phy_i2c.blood 1-505 (chunk A 1-250, chunk B 250-505); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES (both chunks)

- LOW header 4-5 stale said init2 unported. Fixed: now says init2 ported and init1/PHY calibration remain.
- LOW write_reg comment stale "not used by init". Fixed: says used by init2/bias/bbpll, not read probe.
- LOW test duplicate assert reg28==0x20. Fixed: removed duplicate.
- LOW mock regs array shared by non-0x62 blocks; accepted as test-only mock limitation (current tests reset between blocks).
- INFO "complete port" claim rests on disassembly mapping and command-count test 34; chunk A verified call order, chunk B verified mock count/values.

Verified: tail masked block0x67 reg2 bits3:2=1 via write_reg_mask; block0x62 reg0=168/reg11=72/reg2=136; s3_phy_i2c_init2 calls block67 then tail; mock separate regs62; tests full init2 34 writes and values. Gate: check ok, 497 passed, 0 lint findings. S3 target hash unchanged a421c68f5e978bbbc479235550e5e987103c67b187a72cf922ff17ad19d83dc6 (init2 not yet called by app).
