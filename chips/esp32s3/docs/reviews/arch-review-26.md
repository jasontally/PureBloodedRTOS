# Architecture review 26 — ESP32-S3 PHY sar2_init_code and bbtop_wakeup

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two parallel chunks (A lines 1-270, B lines 270-543).

Files read: chips/esp32s3/phy_i2c.blood 1-543; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW chunk A doc said bbtop returns false only on read failure; init2 can also fail. Fixed: comment says failed read or failed init2 write/busy wait.
- INFO sar2 comment did not note bits12..15 dropped; fixed comment.
- LOW mock field `write_count` includes read command words; accepted naming note (not a bug).
- Scope note: chunk A verified function bodies, chunk B verified tests/mock; no blocker/high/medium.

Verified: sar2 writes block0x69 reg4 nibble `(code>>8)&0xF` then reg3 `code&0xFF`; test 0x12AB -> reg4=2, reg3=0xAB, 3 commands. bbtop reads 0x67 reg4/reg6, calls full init2 only when both 16; tests 16/16 -> 36 commands, 16/15 -> 2 commands. Gate: check ok, 497 passed, 0 lint findings. S3 target hash unchanged a421c68f5e978bbbc479235550e5e987103c67b187a72cf922ff17ad19d83dc6.
