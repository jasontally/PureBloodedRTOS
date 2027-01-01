# Architecture review 72 — ESP32-S3 linear_to_db, get_vdd33, txpwr_offset

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_track.blood 1-219 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Verified linear_to_db vectors and shift/NSAU/table math, get_vdd33=3150 calculation, txpwr_offset packed 0x0C4EFF00 and bit22 skip mask.
- LOW skip-path unchanged assertion added (p[0x200] remains 0x0C4EFF00 after changing SAR and calling again); LOW high-bit arithmetic shift test added (0x80000000 shift3 -> 1344, matching Xtensa sra). Shift>34 and >16-bit truncation notes accepted: callers use shift 3 and libphy itself uses extui 16-bit truncation. No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 544 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
