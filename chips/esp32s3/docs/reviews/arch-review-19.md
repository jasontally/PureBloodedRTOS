# Architecture review 19 — ESP32-S3 default PHY init data

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_init_data.blood 1-40 (whole file; 40 lines); skill SKILL.md 1-40 (truncated skill context).

## Verdict: APPROVE WITH NOTES

- NOTE phy_init_data.blood:1-4 — upstream parity with ESP-IDF `phy_init_data.c` not checked by reviewer; values derived from IDF file with CONFIG_ESP_PHY_MAX_TX_POWER=20 dBm.
- NOTE phy_init_data.blood:32-40 — spot checks cover layout only. Fixed: added FNV-1a checksum over all 128 bytes (`0x010C36BA`) to catch transcription errors.
- NOTE reviewer range said 46 lines; file is 40 lines and was read in full.

No blocker/high/medium findings. Gate: check ok, 496 tests passed, 0 lint findings. S3 image hash unchanged b295337975bebfd1158d55536fafc3d61f2657e748f0312b90c0a9df802b771d (data not yet consumed by PHY init). WiFi/BLE still backend=missing.
