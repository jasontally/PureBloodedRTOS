# Architecture review 80 — ESP32-S3 ROM clock/enable and txbbgain helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_rom_reg.blood 1-232 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Verified set_txclk_en clear mask FFFCFFFF/set 30000, set_rxclk_en FFFF3FFF/C000, txbbgain mapping 32->3,128->1,160->4,256->2,else0, disable-preserve tests and table cases.
- LOW enable-test preserve-bits coverage notes accepted (disable path starts all-ones and masks are symmetric; enable from zero covers set path). No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 552 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (release restored and hardware validated).
