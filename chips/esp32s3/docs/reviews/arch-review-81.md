# Architecture review 81 — ESP32-S3 start_tx_tone_step, start_tx_tone, stop_tx_tone

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_tx_tone.blood 1-88; chips/esp32s3/phy_tx_tone_tests.blood 1-96; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Verified step bit26/bit10 control, shifts/masks/high-nibble preservation, bit29 path 6050/6040/6044, start wrapper shift 7/5 masks FFF/3FF and /5 quotients, stop mode 1/2/3/default register clears and end bit writes; hand-checked test values 0x40064/0xC8, 0x204BF48D/0x015BECD1/4, 0x40280/0x100, and stop cases.
- LOW test-coverage notes accepted (a2=a5=0 branch, stop modes 1/3 individually, bit29 6000/61E4 asserts, negative quotient). Info truncating division matches Xtensa signed division. No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 553 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (release restored and hardware validated).
