# Architecture review 75 — ESP32-S3 force_txrx_off, critical helpers, rom_phy_xpd_rf

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`), initial review + fix re-review.

Files read: chips/esp32s3/phy_txrx.blood 1-53; chips/esp32s3/phy_txrx_tests.blood 1-100; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES (after fix)

- Verified force_txrx_off enable/disable sequence and expected FFFFFAFF/FFFFF0FF, xpd_rf order and masks (ANA_CONF 27FFFFFF, 61C0 FFFF5555, 6104 00008004, 610C 08000000, C030 100).
- MEDIUM test mock/tests were in production file: fixed by moving them to chips/esp32s3/phy_txrx_tests.blood under the same namespace. LOW repeated scan helpers and cross-file helper scope notes accepted (ROM helper values confirmed in arch-review-61/67/73). Fix re-review APPROVE WITH NOTES, medium confirmed fixed, no new blocker/high/medium. No open blocker/high findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 547 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
