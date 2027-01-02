# Architecture review 125 — ESP32-S3 chan14_mic_cfg and phy_set_most_tpw

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_basic.blood 55-81 (new tail to EOF); chips/esp32s3/phy_rom_wifi_gain_tests.blood 55-239 (mock + new test tail to EOF).

## Verdict: APPROVE WITH NOTES

- Verified set_most_tpw p[0x98] write then gain call with p[0x1F2]/arg3=0; verified chan14_mic_cfg mask 0xFFFF9FFF with OR 0x2000/0x6000 and source p[0xE4] vs p[0x98]; test arg2==1 discriminates source.
- LOW notes addressed: doc corrected to clear bits14..13 only; second test now sets p2[0xE4]=0x33 distinct from p2[0x98]=0x22. Future notes: exact 0x60006024 assertion and direct set_most_tpw test. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 615 passed, 0 lint findings.
