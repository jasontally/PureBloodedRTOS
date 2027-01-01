# Architecture review 51 — ESP32-S3 set_chan_freq_sw_start

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two chunks.

Files read: chips/esp32s3/phy_hw_freq.blood 1-607 (chunks 1-305, 306-607); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW chunk A retry-miss behaviour undocumented; fixed doc to state 3 misses continue without error before PLL cap read.
- LOW chunk B mock set/get no range guard; accepted note (tests use window or set_sar/get_sar); future guard suggested.
- LOW chunk B test did not assert I2C state/flag branch; fixed by asserting I2C reg5=0x10 reg7=0 unchanged; flag branch covered by correct_rfpll_offset tests.
- Verified E0C4 bit8 clear, correct_rfpll_offset store to p[0xE2], E150 mask/channel field, E0C4 low byte channel<<1 preserving upper, 3 retry loop wait/toggle/delay/wait/E170 field check, PLL cap to p[0x2AA], fence; mock r35000 handling; test expected values.

Gate verified in isolated worktree at HEAD+this change: check ok, 521 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
