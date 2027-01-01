# Architecture review 65 — ESP32-S3 get_rc_dout and rc_cal

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_analog_cal.blood 1-173 (full); skill SKILL.md first.

## Verdict: APPROVE WITH NOTES

- Verified rc_magic_div signed magic/mulsh/shift/sign, get_rc_dout write sequence/select/delay/mask/restores, rc_cal skip/divisors/x/formulas/order/clamp, mock addressing and rc=21 expectations.
- LOW no-op shift removed; LOW skip-path table-preservation assert added. NOTE p[0x2A5]!=0 divisor branch test added (rc=0 -> 16,21,39,4,9,6,15,6); clamp/failure-path notes accepted. No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 536 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
