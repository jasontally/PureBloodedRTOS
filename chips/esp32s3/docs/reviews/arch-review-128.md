# Architecture review 128 — ESP32-S3 ROM cbw40 helper chain

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_chan.blood 48-135 (new helpers to EOF); chips/esp32s3/phy_rom_chan_tests.blood 1-177 (full).

## Verdict: APPROVE WITH NOTES

- Verified mhz2ieee boundaries and division results (2485->10, 0->31), mac_tx_chan_offset low2 writes, cbw40_dig mask FFFFFFF3/(val&1)<<2, cbw40_ana bit clear/set sequence, cbw2040_cfg bit6, and full bb_bss_cbw40 branches 0/1/3/other including CC0C bit0.
- LOW notes accepted/addressed: chan_sext8 is defined at top of same file (verified); generic channel 6 branch test added; ana intermediate writes follow the ported disassembly sequence. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 620 passed, 0 lint findings.
