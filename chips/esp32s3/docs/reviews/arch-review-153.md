# Architecture review 153 — ESP32-S3 AGC saturation gain 32-bit width fix

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read:
- skill SKILL.md (as needed, Blood syntax context)
- chips/esp32s3/phy_rf_init.blood 1-110 and 240-290
- chips/esp32s3/phy_reg.blood 130-145
- chips/esp32s3/phy_param.blood 80-104
- grep across `**/*.blood` for `wifi_agc_sat_gain` and `0xD4u64`

## Verdict: APPROVE WITH NOTES

Code review verified:
- `s3_phy_param_get32` assembles the 32-bit word at `0xD4`; the old `get8(...).to_u32()` truncated it.
- `s3_phy_rom_wifi_agc_sat_gain` takes `u32` and writes both `0x6001C064` and `0x6001C114`; test assert uses the same width as the write.
- `phy_rx_gain.blood:363` writes `set32` at `0xD4` and `phy_rx_dco_tests.blood:564` reads `get32`, so writer and reader agree.
- Single caller of `s3_phy_rom_wifi_agc_sat_gain` on S3 is `phy_rf_init.blood:69`; no truncated caller remains.
- No FFI/unsafe; pure Blood.

LOW notes (accepted, no blocker/high/medium open):
- phy_rf_init.blood:69 stock hardware readback `0x001C2E3B` comes from the rationale/session register dump, not independently re-measured by the reviewer; the test only pins write/read width.
- C6 sibling `chips/esp32c6/phy_reg_init.blood:21` uses a u32 gain and is outside this change.

Hardware: S3 release image `/tmp/s3release/deviceverify-s3.bin` restored at `0x0`, SHA-256 `1355448c...378c`, flash verify ok, port present 60 s, 15 s boot capture clean (`silent=1`, `psram=1`, `lp_core=1`; no panic/WDT). Note: boot ROM prints its SHA-256 comparison warning for this pre-existing release image, then boots normally.

Gate with Blood 0.0.29 fork (`/tmp/blood-dev-v29-rv64`, store `/tmp/stdstore-v29-rv64`): check ok, 677 passed, 0 lint findings.
