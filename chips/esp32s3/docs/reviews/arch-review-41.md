# Architecture review 41 — ESP32-S3 get_rf_freq_cap

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_rfpll.blood 1-395 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW doc listed sdm_out parameter not in signature; fixed doc to name cap_out and state local SDM digits are discarded as caller scratch.
- LOW test only used default band 0; fixed with phy_param[0xF3]=1 case verifying SDM bytes 91/177/59 in block 0x63 and cap [0xAB,0x9A].
- Verified length guard before side effects, read order r5/r7/r6, cap_out untouched on failure, bit extraction bit2/low4, cap[1]=0x80|bit2<<4|low4, 21 reg1 writes.

Gate verified in isolated worktree at HEAD+this file because main tree has unrelated uncommitted apps/QemuRiscv32Probe that fails workspace load: check ok, 511 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
