# Architecture review 71 — ESP32-S3 rx_agc_reg_opt and rx_11b_opt

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_rx_opt.blood 1-142 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Verified all AGC and 11b enable/disable masks, constants, two-step rereads, call order, and hand-checked zero/all-ones expected values.
- LOW all-ones coverage for 11b branches added: enable expects FFFFE1FF/FFFF87F3/FFFF9FFF/FFFFFFE2; disable expects FFFED8FF/FFFF63F4/FFFF6FFF/FFFFFFC8. Info disable C068 assert added (0x404). No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 543 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
