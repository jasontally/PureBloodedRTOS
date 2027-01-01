# Architecture review 18 — ESP32-S3 PHY I2C mask/data helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c.blood 1-149 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- MEDIUM (future write path) phy_i2c.blood:36,94-100 — reviewer suggested rejecting host ids where `s3_phy_i2c_hostid == 0`. Checked against S3 libphy disassembly: `ram_get_i2c_hostid` returns 0 or 1 as two valid master selectors (0 -> 0x6000E000, 1 -> 0x6000E004); libphy `i2c_bbpll_set` uses host id 0x66, which returns 0 and selects master 0. Rejecting 0 would break valid blocks. Clarified in the comment; existing test asserts host 0x66 -> master address 0x6000E000.
- LOW phy_i2c.blood:87-88 — width multiple-of-32 yields empty field; callers keep msb-lsb <= 7 (8-bit result). Accepted ceiling.
- LOW phy_i2c.blood:94-100 — write_reg returns only ready-after-write, not command error; unused until PHY init sequences are ported. Accepted ceiling.

Verified: mask_value tests (0xFF msb3 lsb2 value2 -> 0xFB; msb7 lsb4 value 0xC -> 0xC0); s3_phy_i2c_data 20-byte array and conditional p191/p192 values for both p20d branches; write_reg unused by app/read path. Full suite 495 passed, lint 0, check ok. Target S3 image hash unchanged b295337975bebfd1158d55536fafc3d61f2657e748f0312b90c0a9df802b771d. No blocker/high findings.
