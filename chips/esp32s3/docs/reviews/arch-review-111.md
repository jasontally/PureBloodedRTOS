# Architecture review 111 — ESP32-S3 ROM PBUS read and loopback helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_pbus.blood 1-45; chips/esp32s3/phy_rom_reg.blood 78-100; chips/esp32s3/phy_tx_cal.blood 66-78; chips/esp32s3/phy_rom_pbus_rd_tests.blood 1-161 (full).

## Verdict: APPROVE WITH NOTES

- Verified pbus_rd_addr table (blocks 0..4 and default), pbus_rd_shift table, 9-bit extraction, loopback_mode_en block 0x67 bit6 write then TX/RX clock enables with bounded I2C failure return, and expected loopback test values.
- NOTES accepted: two test assertions use zero-value registers (non-discriminating but harmless); loopback expected values rely on set_txclk_en/rxclk_en helpers outside range (covered by full gate and existing tests); txcal_sext8 definition outside range (existing helper already reviewed, sign-extends low 8 bits).
- No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 590 passed, 0 lint findings.
