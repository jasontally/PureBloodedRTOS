# Architecture review 152 — C6 PHY I2C and BLE delegation to shared radio helpers

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32c6/phy_i2c.blood 1-239 (full); chips/esp32s3/package.blood 1-12; chips/esp32c6/ble.blood 45-105; skill SKILL.md 1-216.

## Verdict: APPROVE / APPROVE WITH NOTES

- C6 PHY I2C review: APPROVE WITH NOTES. NOTE pre-existing documented gap: write path omits ROM CONF2 RMW (phy_i2c.blood:116-119); not a regression, tracked in file with ceiling/upgrade path. Verified shared mask 0x223, read/write command delegation, field extraction, read-mask tables, master selection, and test expectations.
- C6 BLE review: APPROVE, no findings. Verified aliases for access address/CRC/connect/scan constants and delegation of channel offset/whitening to platform/radio/ble_phy.blood; C6-specific PKT_FMT2/RX_WINDOW/chain/timing values remain in C6.

Gate: check ok, 502 passed, 0 lint findings. C6 image d3bd407003b4601facf512367b727e01e2d52d7d97d6ded097270c460569ed64 booted silent=1 mp3=1 bt_bb_init=1 ble_mac_tx=1 ble_ll=1; UART S ack status screen=0 frame=5026 us=21.
