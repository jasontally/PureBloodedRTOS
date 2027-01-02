# Architecture review 91 — ESP32-S3 pwdet_code_cal orchestration

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_pwdet.blood 1-92 (full); chips/esp32s3/phy_pwdet_code_cal_tests.blood 1-114 (full).

## Verdict: APPROVE WITH NOTES

- Verified skip on p[0x120] bit24, calibration order txcal_debuge_mode -> pwdet_ref_code(80) -> txcal_work_mode, failure restores work mode and leaves bit24 clear, success sets bit24.
- Tests cover success values/flag, skip path, and SAR-failure path; mock asserts on unmapped addresses. LOW test-clarity note addressed with explicit comment. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 565 passed, 0 lint findings.
