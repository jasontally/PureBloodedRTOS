# Architecture review 30 — ESP32-S3 PHY btbb_wifi_bb_cfg2 and ram_fe_i2c_reg_renew

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two parallel chunks (A lines 1-380, B lines 380-766).

Files read: chips/esp32s3/phy_i2c.blood 1-766; skill SKILL.md 1-216 (A) / 1-200 (B).

## Verdict: APPROVE WITH NOTES

- LOW chunk A doc said 0x600060FC low byte=0xC800 but code sets bits8..15=0xC8 and clears low byte. Fixed comment.
- LOW chunk B mock shares regs array for all non-0x62 blocks, so block identity of reg5=0xAA isn't distinguished. Accepted low test-mock limitation; tests reset between blocks.
- Both chunks verified register values/masks/order, CONF2 preamble, btbb_wifi_bb_cfg2 OR 0x000F000B, block0x66 reg5 write return, mock fields/reset/accessor/test values.

Gate: check ok, 497 passed, 0 lint findings. S3 target hash unchanged fa8c152ca56f1ccb369c0d3b3834d19330ed86e671f01efab92ccf5859adb392 (unused by app).
