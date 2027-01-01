# Architecture review 1 — shared radio PHY I2C and BLE PHY helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: platform/radio/phy_i2c.blood 1-134; platform/radio/ble_phy.blood 1-47; platform/radio/package.blood 1-8; docs/stack.md 1-91; skill SKILL.md 1-120.

## Verdict: APPROVE WITH NOTES

- LOW mask_value/field: 32-bit width wraps to zero/empty mask, impossible for 8-bit callers. Fixed: documented 8-bit field precondition.
- LOW BLE connect/scan type+len constants were not asserted. Fixed: added asserts for CONNECT_IND 5/34 and SCAN_REQ 3/12.
- LOW busy-poll mock lives in normal package code as priv, not test-gated. Accepted: matches existing chip-module test mocks in this workspace; not exported.
- Verified command words/masks, field extraction values, C6 mask 0x223 and S3 mask 0x227, bounded polling counts, BLE channel offsets/whitening/access address/CRC, and docs/stack.md dependencies.

Gate: check ok, 502 passed, 0 lint findings. C6 image d3bd407003b4601facf512367b727e01e2d52d7d97d6ded097270c460569ed64 booted silent=1 mp3=1 bt_bb_init=1 ble_mac_tx=1 ble_ll=1 and UART S ack; S3 image hash unchanged 6ef427f4fdb956c6e9bb6f022e32667d720875505238891ae1f4c73f53458a59.
