# Architecture review 38 — ESP32-S3 rfpll_set_freq, restart_cal, wait_rfpll_cal_end

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_rfpll.blood 1-247 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW header said RF-PLL calibration/synthesis still to be ported; fixed to list ported helpers and remaining calibration.
- LOW sign-extension branch for offset>=32768 untested; fixed with offset 0xFFF8 test expecting [48,102,84].
- LOW parameter delay_us was a function; renamed to delay.
- NOTE no range guard and truncating division/&0xFF digit wrap for negative num matches libphy/C semantics; documented in function comment.
- Hand-verified all rfpll_set_freq test cases (2412 band 0/1/2, offset 8, offset 0xFFF8), i32 bounds, restart_cal bit sequence 0x80->0xC0->0xC0->0xE0->0xA0, wait loop reg7 bit1 true/false.

Gate verified in isolated git worktree at HEAD+this file because the main tree has unrelated uncommitted apps/QemuRiscv32Probe code that fails workspace load: check ok, 509 passed, 0 lint findings. S3 target image hash unchanged c0183934dce4ea246fdbce92118fceac014774809e897071674ca303f5fe967e (boot/R hardware validated earlier).
