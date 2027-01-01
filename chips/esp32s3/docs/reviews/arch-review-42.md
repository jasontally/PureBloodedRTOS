# Architecture review 42 — ESP32-S3 phy_param 32-bit accessors and save_pbus_reg

Reviewer: fresh Haiku 5.5 subagent (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_pbus.blood 1-76 (full); chips/esp32s3/phy_param.blood 1-126 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW redundant `!= 0` assert in phy_pbus test duplicated the exact-value assertion; removed.
- LOW get32/set32 do not assert bounds; out-of-range traps via array indexing, no silent corruption. Accepted.
- Verified register addresses 0x600060E0..F4, phy_param offsets 0x2AC..0x2C0 inside 740 bytes, little-endian get32/set32 byte layout, mock asserts on unexpected addresses/writes.

Gate verified in isolated worktree at HEAD+this change due main tree unrelated uncommitted apps/QemuRiscv32Probe workspace load failure: check ok, 512 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
