# Architecture review 132 — ESP32-S3 chip_v7_set_chan_misc

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_chan.blood 1-21 (full); chips/esp32s3/phy_tx_pwctrl_tests.blood 548-590 (test to EOF).

## Verdict: APPROVE WITH NOTES

- Verified wr_rx_gain_mem argument order, count p[0x1F6]+1, rom_set_chan_reg(1), rom_wifi_set_tx_gain(channel,0), and test txcap/0x60006024 effects.
- LOW notes: doc wording for arg4/stack1 clarified here: arg4 is a 1-byte copy of p[0xF1] and the final stack1 parameter is unused in the arg3!=0 path, matching ROM's zero stack slot; p[0x1F6]+1 byte wrap matches ROM's l8ui count; failure-path branch not separately tested. No blocker/high/medium findings.
