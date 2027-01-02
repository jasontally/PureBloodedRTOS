# Architecture review 119 — ESP32-S3 ROM BT gain helpers and bt_tx_gain_init

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_bt_gain.blood 1-121 (full); chips/esp32s3/phy_bt_init.blood 168-195.

## Verdict: APPROVE WITH NOTES

- Verified get_tx_gain_value sign extension/threshold scan/count-1 fallback (count 0 returns index 255 as ROM), 16-iteration bt_get_tx_gain sweep/delta/out updates, set_tx_gain_mem mode-dependent selection/packing/write order, bt_set_tx_gain offsets/start 0x9C/step 3/dig-gain slice, and bt_tx_gain_init order with documented fail-fast bool divergence.
- LOW notes addressed: garbled step comment corrected to (step<<2)&0xff; threshold count 14 documented as ROM caller's fixed count; s3_bt_txpwr_freq naming is existing helper from prior commit. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 607 passed, 0 lint findings.
