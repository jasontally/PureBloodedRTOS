# Architecture review 89 — ESP32-S3 get_tone_sar_dout helper

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_pwdet.blood 1-54 (full); chips/esp32s3/phy_pwdet_tests.blood 1-102 (full).

## Verdict: APPROVE WITH NOTES

- Verified count=0 guard, u32 sum safety, tone-start/read-failure returns 0, 13-bit mask behavior, mock addresses.
- LOW notes: removed redundant 0xFFFF mask; added max_polls=0 timeout case and explicit count=1/count=2 checks. Distinct-sample averaging remains a mock limitation accepted (count=1 exact sample1 check plus repeat count test).
- NOTE: rom_read_sar_dout 13-bit mask is owned/tested in phy_sar; host gate covers integration. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 561 passed, 0 lint findings.
