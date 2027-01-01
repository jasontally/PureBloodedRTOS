# Architecture review 76 — ESP32-S3 chip_v7_set_chan_ana and chip_v7_set_chan_offset

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_rf_init.blood 1-308 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Verified band source and store order in set_chan_ana; offset rounding (offset+2)&-4, sext8 p21F*8 adjustment, paired critical enter/exit with no early return, AGC disable/enable around rfpll set, fence, and expected 5->4 and 0xFE -> -12 test values.
- Notes only: callees outside range previously reviewed; i16 boundary wrap matches libphy 16-bit store. No blocker/high/medium/low findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 548 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
