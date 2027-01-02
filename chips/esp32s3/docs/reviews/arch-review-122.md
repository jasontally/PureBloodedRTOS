# Architecture review 122 — ESP32-S3 ROM Wi-Fi gain helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_wifi_gain.blood 1-65 (full); chips/esp32s3/phy_rom_wifi_gain_tests.blood 1-50 (full).

## Verdict: APPROVE WITH NOTES

- Verified rate nibble selection (rates 3..11 low/high of arg5[(rate-3)/2], even low/odd high), clamp to 10, rate-0 guard, offset groups (o[1]<<2 for i<2, o[0]<<2 for 2..11, o[2]<<2 for i>=12), signed min with sext8(arg3), and test traces.
- LOW notes addressed: explicit 0x10F=0 set in test; rate-0 test added; doc reworded to "rate 0 returns zeros"; negative arg3=-5 test added asserting cap 0xFB and raw negative 0xF0 pass-through. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 610 passed, 0 lint findings.
