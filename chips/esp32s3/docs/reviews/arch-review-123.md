# Architecture review 123 — ESP32-S3 ROM channel interpolation and Wi-Fi dig gain

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_wifi_gain.blood 65-120 (full new helpers to EOF); chips/esp32s3/phy_rom_wifi_gain_tests.blood 55-136 (mock + new tests to EOF).

## Verdict: APPROVE WITH NOTES

- Verified set_chan_cal_interp ranges/interpolation/unsigned base/&0xff and hand-checked tests including negative base; verified wifi_tx_dig_gain short-buffer guard, +4/+2 mutations, three LE words, repeated-byte fourth word, and all four register expectations.
- LOW test note addressed: added negative diff=-7, idx=2 case (-14/5 truncates to -2 -> result 8) covering negative quotient truncation toward zero. Note on wifi_gain_sext8 outside range covered by main gate/prior source. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 612 passed, 0 lint findings.
