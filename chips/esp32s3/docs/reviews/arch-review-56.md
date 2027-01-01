# Architecture review 56 — ESP32-S3 ant_init, dig_reg_backup, agc_reg_init

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two chunks.

Files read: chips/esp32s3/phy_reg.blood 1-523 (chunks 1-280, 281-523); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Chunk A: APPROVE WITH NOTES. Verified ant_init masks/constants, dig_reg_backup 21-entry address table and len guard, agc_reg_init wrap_sub/field masks/constants. LOW doc fixes applied: "AND with 0xFFFFE800", parameter name `regs`.
- Chunk B: APPROVE WITH NOTES. Verified 18 new mock addresses to indices 31-48 (total 49, no duplicates), mock reset/set/get use map and array length 49, ant_init/dig-backup/agc expected values and short-len false path. Scope note: 60B0/B4/B8 entries and backup address list are in chunk A (verified there). No blocker/high findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 526 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
