# Architecture review 34 — ESP32-S3 PHY phy_param and ram_phy_i2c_init1 port

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c_init.blood 1-246; chips/esp32s3/phy_param.blood 1-104; chips/esp32s3/phy_i2c.blood 340-352; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW phy_param table test covered only 7 bytes. Fixed: added full-table FNV-1a checksum test (0xB11D0CA6 matches extracted .data.phy_param).
- LOW mock never returned busy so parallel-write timeout path untested. Fixed: mock busy_left; new test sets busy=64, max_polls=8, asserts init1 false, cmd_count=2, conf2_count=1.
- NOTE bounded polling is stricter than libphy unbounded waits; documented and to confirm on hardware before full PHY init relies on it.
- Verified ROM mst0 mask table/0x100 for 0x6b, CONF2 mask preserving low nibble and 0x1FE00 restore, parallel command encoding/arguments, 10 write pairs with phy_param[189..208], read 0x69 reg4 bits3:0, and SAR2 code 0x578 -> high 5/low 0x78 writes.

Gate: check ok, 506 passed, 0 lint findings. S3 target image hash unchanged 6ef427f4fdb956c6e9bb6f022e32667d720875505238891ae1f4c73f53458a59 (unused by app).
