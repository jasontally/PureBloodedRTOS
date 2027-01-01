# Architecture review 54 — ESP32-S3 AGC sat, BT filter, TX dig gain helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_reg.blood 1-391 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW module doc header did not list new helpers; fixed to include wifi AGC sat gain, BT filter, wifi/BT tx dig gain, set_tx_dig_gain.
- NIT redundant &0xff on u8 byte13 removed.
- NIT optional bit19 note skipped (no behavior change).
- Hand-verified masks/expected values: bt filter 6100=02C00000, wifi gain words 44332211/88776655/CCBBAA99/EEEEEE0D, bt words 04030201..100F0E0D, tx dig gain true 6000=FBFFFFFF/6088=FFFF3AFF, false 6000=04000000/6088=FFFF00FF, mock 31 addresses.

Gate verified in isolated worktree at HEAD+this change: check ok, 524 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
