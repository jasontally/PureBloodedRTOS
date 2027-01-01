# Architecture review 77 — ESP32-S3 bt_chan_pwr_interp and bt_txpwr_freq

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_bt_cal.blood 1-53; chips/esp32s3/phy_bt_cal_tests.blood 1-70; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Verified three interpolation channel ranges and signed truncating /25 math, hand-checked test values F1/F5/F6/F6/00/01/14, bt_txpwr_freq loop/E0C4/E148 writes and final FC/00DA0000.
- LOW inconsistent length guard fixed (all three bytes require len>=3); LOW E0C0 preservation test added (preset 0x12345678 -> E148 0x12DA5678). Note truncation semantics accepted (compiler magic equivalent). No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 549 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (release restored and hardware validated).
