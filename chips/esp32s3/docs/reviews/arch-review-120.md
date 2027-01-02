# Architecture review 120 — ESP32-S3 BT gain helper tests

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_tx_pwctrl_tests.blood 1-170 and 360-457; chips/esp32s3/phy_rom_bt_gain.blood 1-121; chips/esp32s3/phy_bt_init.blood 168-195.

## Verdict: APPROVE WITH NOTES

- Hand-traced get_tx_gain_value cases (indices 2/0/2, output 251), bt_get_tx_gain sweep rows 0/1/5/10, and set_tx_gain_mem packing last-two CC writes/C8 index; verified non-overlapping 0x19A-0x1A9 and 0x1AA-0x1B9 regions.
- LOW notes addressed: garbled step comment fixed; threshold count 14 documented; test comment added explaining seeded reg31 0x44 is intentionally restored from saved reg30 0x33. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 607 passed, 0 lint findings.
