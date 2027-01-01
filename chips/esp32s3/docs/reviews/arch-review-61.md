# Architecture review 61 — ESP32-S3 ROM PBUS helpers and iq_corr_enable

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), one per file.

Files read: chips/esp32s3/phy_rom_pbus.blood 1-208 (full), chips/esp32s3/phy_rom_init.blood 1-199 (full); skill SKILL.md 1-216 / 1-60.

## Verdict: APPROVE WITH NOTES

- phy_rom_pbus.blood: APPROVE WITH NOTES. Hand-verified force_test mask/word/clear (final FFFE8011), timeout false path, debug/work SYSCON gating and top pulse, xpd_rx_off final 0x10004, xpd_tx_off final 0x8000, set_dco order. LOW: assert set_dco final 6104; added assert 0x0001110C. NOTE mock unmapped assert accepted.
- phy_rom_init.blood: APPROVE WITH NOTES. Verified rom_iq_corr_enable OR 0x18001800 on 0x6000607C, mock index map, reset-zero test. LOW: add OR preserve-bits test; added 0x00010001 -> 0x18011801. No blocker/high findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 531 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
