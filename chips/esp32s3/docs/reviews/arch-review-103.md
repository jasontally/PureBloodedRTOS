# Architecture review 103 — ESP32-S3 antenna and FTM helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_feature.blood 1-62 (full); chips/esp32s3/phy_feature_tests.blood 1-123 (full).

## Verdict: APPROVE WITH NOTES

- Verified ant_dft bit11 mask/enable, ant_bttx top8/low8 masks, FTM bases 253/199/151 plus internal delay low16, and test vectors.
- LOW doc stray token fixed before commit. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 578 passed, 0 lint findings.
