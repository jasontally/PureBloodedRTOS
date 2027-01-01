# Architecture review 63 — ESP32-S3 ROM PWDET init helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_rom_pwdet.blood 1-140 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Hand-verified all register writes for rom_pwdet_sar2_init, rom_en_pwdet, rom_tx_pwctrl_bg_init and expected all-ones/zero/chained test values.
- LOW naming prefix s3_ accepted for consistency with existing esp32s3 API; LOW en_pwdet test missing 8834/8830 asserts fixed (asserts 40000000/80000000). No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 534 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
