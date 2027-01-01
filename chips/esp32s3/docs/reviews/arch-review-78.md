# Architecture review 78 — ESP32-S3 tx_gain_set

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_tx_gain.blood 1-44; chips/esp32s3/phy_tx_gain_tests.blood 1-26; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Verified table lengths/values matching extracted rodata, offset ranges 0x0E..0x1F / 0x20..0x43 / 0x44..0x67, selector p[0x20D], p[0x20C] 6/8, base index 6/8, subtraction arithmetic against hand values (55,47,-141 and 40..-112), base read after fill.
- LOW wrapping-overflow test and full 18-entry coverage notes accepted (tables/offset checks and representative variants pass; wrapping_sub matches libphy 16-bit store). Note param helpers outside range previously reviewed. No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 550 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (release restored and hardware validated).
