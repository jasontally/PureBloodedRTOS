# Architecture review 127 — ESP32-S3 ROM rx_comp and noise_floor

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_chan.blood 1-46 (full); chips/esp32s3/phy_rom_chan_tests.blood 1-109 (full; boundary cases added after review).

## Verdict: APPROVE WITH NOTES

- Verified channel group selection, C02C low8 mask, C0A0 top8 addition/sign extension, C0D0 mask 0xFFFE01FF and mid<<9, noise clamp logic / mask 0xFFFF801F / bit4, and all recomputed test expectations including negative table byte.
- LOW notes accepted/addressed: offsets are internal constants (guard future external use); noise boundary tests -351/-391/-392 added for -352 clamp, unchanged -391, and unchanged -392. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 618 passed, 0 lint findings.
