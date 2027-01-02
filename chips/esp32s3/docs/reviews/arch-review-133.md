# Architecture review 133 — ESP32-S3 chip_v7_set_chan and ROM AGC helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_reg.blood 55-88; chips/esp32s3/phy_chan.blood 1-80; chips/esp32s3/phy_tx_pwctrl_tests.blood 590-624.

## Verdict: APPROVE WITH NOTES

- Verified ROM AGC register writes, channel-change flag/params, PLL/cbw40/misc/ch14/11p ordering, and AGC/TX-RX restoration on failure.
- LOW notes: test covers success path only (ch14/11p/failure/unchanged-channel paths not separately asserted); ignored return of s3_rom_bb_bss_cbw40 is correct because it returns void. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 626 passed, 0 lint findings.
