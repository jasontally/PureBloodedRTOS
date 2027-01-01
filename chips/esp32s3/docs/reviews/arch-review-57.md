# Architecture review 57 — ESP32-S3 phy_freq_correct

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two chunks.

Files read: chips/esp32s3/phy_reg.blood 1-614 (chunks 1-320, 321-614); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Chunk A: APPROVE WITH NOTES. Verified disable path masks/OR and fence before return; enable q=(offset*2)/5, D030/6090 250 fields, 6070 clear bit30, 6064 0xF4240, 6068 masked sum, threshold t 2/61/31, C850 two-stage mask/OR, CC98 q&0x3FF. LOW doc "timer" wording fixed; truncation-toward-zero test added (offset -3 -> q=-1, expects 6068=000F423F, C850=3FFF, CC98=03FF).
- Chunk B: APPROVE WITH NOTES. Verified 7 new mock addresses indices 49-55, [u32;56] bounds, reset before scenarios, and expected values positive/negative; expected values cross-check in chunk A. No blocker/high findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 527 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
