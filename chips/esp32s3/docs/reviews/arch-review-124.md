# Architecture review 124 — ESP32-S3 ROM wifi get/set TX gain

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_wifi_gain.blood 122-168 (full new tail to EOF); chips/esp32s3/phy_rom_wifi_gain_tests.blood 55-199 (mock + new tests to EOF).

## Verdict: APPROVE WITH NOTES

- Verified wifi_get_tx_gain 14-iteration loop, short-slice false, target formula, get_tx_gain_value offsets/count, writes to 0x1BA+i / 0x1C8+2i / 0x1E4+i; verified wifi_set_tx_gain early return, target generation, arg5/arg6 wiring, set_tx_gain_mem args, and dig-gain slice.
- LOW notes accepted: discarded bool from wifi_get_tx_gain is structurally always true for 14-byte local targets; interp hoist is a speed nit; p[0x1C7] is indeed delta row index 13 (0x1BA+13); full smoke value assertion could be strengthened future work. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 614 passed, 0 lint findings.
