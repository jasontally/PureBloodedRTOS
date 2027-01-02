# Architecture review 150 — ESP32-S3 BLE core LP clock and version probe

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) + re-review of docs fixes.

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/ble.blood 1-99 (EOF) and 1-40; chips/esp32s3/radio.blood 10-117 (EOF); apps/PureBloodedDeviceVerifyS3/README.md 54-66, 108-124.

## Verdict: APPROVE WITH NOTES (after MEDIUM resolution)

- Verified S3_WIFI_CLK_BT_EXTRA_MASK bits 11/16/17 disjoint from common/phy/rng and added to clock enable and probe want mask; radio test pins constants; BLE register addresses/expected version 0x09001B00 and mock test cover LP-clock writes and mismatch.
- MEDIUM README contradiction fixed: BLE core LP-clock/version probe now listed under ported/hardware-verified, remaining gaps Wi-Fi MAC/controller and BLE MAC/advertising/connection. LOW docs notes fixed: probe/version precondition documented and LP-clock values cited to esp-open-radio S15/E203. Hardware capture ble_ver=151001856(0x09001B00) ble_core=1, 60s port stability, release artifact restored hash 1355448c. No blocker/high/medium remain.

Gate verified in isolated worktree: check ok, 669 passed, 0 lint findings.
