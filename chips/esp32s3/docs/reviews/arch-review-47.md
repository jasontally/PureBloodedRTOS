# Architecture review 47 — ESP32-S3 phy_set_freq and set_rf_freq_offset wrappers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_rfpll.blood 1-448 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW s3_phy_set_rfpll_freq took an input out buffer that was overwritten; removed parameter and pass local [0;3]; updated get_rf_freq_cap and direct test call.
- INFO docs for wrappers did not mention delay/max_polls; updated docs.
- Verified band selection phy_param[0xF3] vs explicit band, call argument order, SDM test vectors band0 48/102/102 and band1 91/177/59.

Gate verified in isolated worktree at HEAD+this change due main tree unrelated uncommitted apps/QemuRiscv32Probe workspace load failure: check ok, 517 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
