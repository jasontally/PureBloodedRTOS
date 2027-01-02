# Architecture review 145 — ESP32-S3 set_rx_gain_param and cal_dc offset correction

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`); initial scope returned INCOMPLETE and was re-run with cal_dc loop/wrapper and pbus workmode included.

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rx_gain.blood 190-273 (EOF); chips/esp32s3/phy_rx_dc.blood 437-615 (cal_dc full + next); chips/esp32s3/phy_rom_pbus.blood 82-142; chips/esp32s3/phy_rx_dco_tests.blood 490-518 (EOF).

## Verdict: APPROVE WITH NOTES

- Verified wrapper failure cleanup (C07C bit27, C110 bits15/14, workmode), success body ordering, mode1/mode0 cal_dc argument/index wiring, corrected channel1/channel2 force-test offsets and p+0x290/p+0x248 write targets, channel2 8-byte stride and 14-word sort bounds, and test slot expectations.
- Confirmed pbus_workmode does not clear C110 bit14; cal_dc's always-run set_rxclk_en(false) clears bits15..14 on success and failure. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 660 passed, 0 lint findings.
