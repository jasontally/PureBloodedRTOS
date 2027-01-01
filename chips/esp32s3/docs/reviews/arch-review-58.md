# Architecture review 58 — ESP32-S3 noisefloor, RIFS, fetx delay, pbus reg, txrate power offset

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two chunks.

Files read: chips/esp32s3/phy_reg.blood 1-755 (chunks 1-380, 381-755); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Chunk A: APPROVE WITH NOTES. Verified read_hw_noisefloor masking/subtract/arithmetic shift, wifi_rifs bit0, get_fetx_delay bit30/low9, ram_set_pbus_reg 6 words 0x2AC..0x2C0 -> 60E0..F4, txrate_power_offset 16 constants. LOW doc bits31..23 -> bits30..23 fixed. Scope note: param helpers and Mmio signatures outside file, previously reviewed.
- Chunk B: APPROVE WITH NOTES. Verified 24 new mock entries indices 56-79, [u32;80] bounds, tests for noisefloor/rifs/fetx/pbus/txrate values. Scope note: function bodies in chunk A. No blocker/high findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 528 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
