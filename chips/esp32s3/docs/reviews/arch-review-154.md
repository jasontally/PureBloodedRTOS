# Architecture review 154 — ESP32-S3 PHY init fixes and init-param mapping

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read:
- skill SKILL.md (as needed)
- chips/esp32s3/phy_reg.blood 235-290, 735-765
- chips/esp32s3/phy_rx_gain.blood 270-365
- chips/esp32s3/phy_init_data.blood 1-45
- chips/esp32s3/phy_param.blood 1-235
- vendor reference lookups in `/tmp/rom_full.txt` and `/tmp/dis/phy_rx_gain_phyall.txt` (grep only by reviewer)

## Verdict: APPROVE WITH NOTES

Code review verified:
- `s3_phy_rom_agc_reg_init` masks/ORs and updated test match (C13C `0x01300000`, C094 `0x124`, C0A4/C02C/C05C unchanged); AGC saturation gain width fix from review 153 retained.
- `t_c1`/`t_c2` arrays are 15 bytes each and match the vendor `.rodata` sequences (`[0,0,0,0,0,0,4,8,10]` and `[0,0,0,0,0,0,4,4,8]`).
- `s3_phy_init_param_from_init_data` maps `init_data` to `p[0xF2..0x120]`, clamps TX power with chip-version limits, handles short input, and tests cover both limit arrays and the 9-byte block.
- No FFI/unsafe; pure Blood.

Vendor matches independently checked in this session from extracted vendor objects/ROM:
- ROM `rom_agc_reg_init` at 0x40038C5C writes constant 0x01300000 to 0x6001C13C bits18+ and constant 0x124 to 0x6001C094 bits2/5/8; `s3_phy_rom_agc_reg_init` now matches.
- libphy `phy_rx_gain.o` `.rodata` at offsets 0x49/0x3a holds the corrected C1/C2 arrays.
- libphy `register_chipv7_phy_init_param` disassembly matches the new mapping and both max-power limit arrays from IDF `phy_init_data.c`.

LOW notes (addressed/closed):
- phy_param.blood doc now documents the `init_data[73] & 0x7F` extui mask and 8-bit rate fields.
- Vendor byte comparison noted by the reviewer was completed by the session above.

Host gate (Blood 0.0.29 fork, `/tmp/stdstore-v29-rv64`): check ok, 678 tests passed, 0 lint findings.

Hardware status: S3 USB device detached during a stock PHY probe and did not re-enumerate after host-side reset/replug attempts; no hardware validation of these new PHY fixes yet. S3 release image must be restored when the port returns.
