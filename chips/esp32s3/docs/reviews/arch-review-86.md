# Architecture review 86 — ESP32-S3 txcal_work_mode helper

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_tx_cal.blood 1-11 (full); chips/esp32s3/phy_tx_cal_tests.blood 1-75 (full).

## Verdict: APPROVE WITH NOTES

- Verified helper order: stop_tx_tone(1), rom_set_txclk_en(false), rom_pbus_xpd_rx_on(0,max_polls), rom_pbus_workmode(delay); test asserts tone 6000=0x04000000, 61E4=0, pbus 6104=0x00010004, txclk bits cleared.
- LOW note addressed: added comment that libphy txcal_work_mode ignores xpd_rx_on status.
- No blocker/high/medium findings. Callees previously reviewed in their owning modules.

Gate verified in isolated worktree: check ok, 557 passed, 0 lint findings.
