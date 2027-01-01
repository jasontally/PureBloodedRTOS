# Architecture review 37 — ESP32-S3 PHY correct_rfpll_offset and write_rfpll_sdm

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two parallel chunks.

Files read: chips/esp32s3/phy_freq.blood 1-349 (full); chips/esp32s3/phy_rfpll.blood 1-169 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- NOTE phy_freq: negative non-exact signed shift case not tested. Fixed: added target 0xFFF9 (-7), flag 0, stored 0 -> expected 0xFFF0 and data 0x00FFFFF0 (pins arithmetic shift).
- NOTE phy_freq: no fails clause and stored writeback left to caller; matches contract.
- LOW phy_rfpll: busy test covers only first write; mid-sequence failure not separately tested. Accepted low: each step uses the same checked write_reg early-return pattern; final result returned.
- LOW phy_rfpll: success test does not explicitly assert block 0x62 unchanged. Accepted low: mock block slots are disjoint and reset to zero before the 0x63 writes; existing 0x62 cap tests remain.
- Verified correct_rfpll_offset sign extension/scaling/truncation, delta on low 24 bits, 85 strobe entries with ctrl low byte starting 1 step 3 (final 0xFD); write_rfpll_sdm sequence block0x63 reg0=7, reg3/4/5 bytes, reg0=23.

Gate: check ok, 508 passed, 0 lint findings. S3 image hash unchanged c0183934dce4ea246fdbce92118fceac014774809e897071674ca303f5fe967e (hardware validated with boot/R).
