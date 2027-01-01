# Architecture review 70 — ESP32-S3 ROM bbfreq_init, index_to_txbbgain, pbus_xpd_tx_on

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), one per file.

Files read: chips/esp32s3/phy_rom_init.blood 1-289 (full); chips/esp32s3/phy_rom_pbus.blood 1-241 (full); skill SKILL.md 1-216.

## Verdict: APPROVE / APPROVE WITH NOTES

- phy_rom_init.blood: APPROVE. Recomputed all expected values for i2cmst/fe/iq_corr/AGC/bbfreq and txbbgain table/out-of-range; 21-entry mock map bounds verified. No findings.
- phy_rom_pbus.blood: APPROVE WITH NOTES. Verified xpd_tx_on order, short-circuit returns, final 0x00010010; LOW intermediate-write observability and arg naming notes accepted (ROM-driven sequence with final-write assertion; intermediate values covered by force_test unit tests). No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 542 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
