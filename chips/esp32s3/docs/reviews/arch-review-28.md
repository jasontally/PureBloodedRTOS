# Architecture review 28 — ESP32-S3 PHY open_i2c_xpd and wifi_enable_set

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two parallel chunks (A lines 1-330, B lines 330-657).

Files read: chips/esp32s3/phy_i2c.blood 1-657; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- NOTE header attribution only mentioned phy_i2c.o; fixed to include phy_reg.o.
- LOW tests started from zero, did not prove OR semantics/preserved bits. Fixed: mock set_ana/set_opt; tests pre-set ana=5,opt=0x10 -> 0xF8000005/0x90; sys=0xF0 -> 0xF2 -> 0xF0.
- Both chunks verified addresses/masks/fences, read/write mock ordering, accessors and reset.

Gate: check ok, 497 passed, 0 lint findings. S3 target hash unchanged a421c68f5e978bbbc479235550e5e987103c67b187a72cf922ff17ad19d83dc6 (unused by app).
