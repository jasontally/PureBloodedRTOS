# Architecture review 48 — ESP32-S3 PHY SAR/PKDet/bias helpers

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two rounds.

Files read: chips/esp32s3/phy_sar.blood 1-245 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

Round 1 APPROVE WITH NOTES:
- MEDIUM get_bias_ref_code reg7 write failure left reg2 bit1 set. Fixed: clear reg2 bit1 before returning None.
- LOW dout test did not exercise low-13 mask; fixed with 0xE123/0xFABC asserting 0x0123/0x1ABC.
- LOW pkdet timeout partial writes undocumented; fixed ceiling comment naming restoration upgrade path.
- LOW duplicate E060 read; removed using old.

Round 2 APPROVE WITH NOTES:
- Verified reg2 bit1 cleanup on reg7 failure and cleanup even when SAR result None; dout masking, pkdet/timeout comment, E060 save/restore.
- LOW final clear failure on reg7 (or reg2) has no retry; fixed with ceiling comment naming retry upgrade path.
- LOW failure paths untested. Added SAR timeout test asserting get_bias_ref_code returns None and reg2/reg7 restored (0xA0/0x01).

Gate verified in isolated worktree at HEAD+this change due main tree unrelated uncommitted apps/QemuRiscv32Probe workspace load failure: check ok, 518 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
