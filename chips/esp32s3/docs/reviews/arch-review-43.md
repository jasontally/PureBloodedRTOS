# Architecture review 43 — ESP32-S3 ram_bb_reg_init and rom_phy_bbpll_cal

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_reg.blood 1-108 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW mock get/set silently returned/ignored unknown addresses while read32/write32 asserted; fixed with assert false in both.
- Verified ram_bb_reg_init writes 0x170433AF to 0x6001CC48, ORs 0x6000 into 0x6001C400, fence; rom_phy_bbpll_cal RMW mask 0xFFFFFFF3 OR 8/4 preserving other bits; test arithmetic matches.

Gate verified in isolated worktree at HEAD+this change due main tree unrelated uncommitted apps/QemuRiscv32Probe workspace load failure: check ok, 513 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
