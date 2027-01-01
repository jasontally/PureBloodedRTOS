# Architecture review 69 — ESP32-S3 pbus_xpd_rx_on, force_rx_gain_trig, check_rx_sat

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two files + fix re-review.

Files read: chips/esp32s3/phy_rx_cal.blood 1-160; chips/esp32s3/phy_rom_pbus.blood 1-222; fix re-review lines 1-70, 135-162 and 195-225; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES (after fix)

- phy_rom_pbus.blood: APPROVE WITH NOTES. Verified xpd_rx_on sequence and final 0x00018D04, timeout path test added (6110 bit31, max_polls 3 -> false), low doc note accepted.
- phy_rx_cal.blood first review: CHANGES REQUESTED. HIGH doc said flag when sample exceeds 69; libphy disasm confirms bltu 69,sample skips increment, so code/test <=69 is correct and doc fixed to "any sample <= 69 (count != 0)". MEDIUM vacuous assertion clarified with comment that debugmode sets 6104 bit0 and workmode clears it. force_rx_gain_trig arithmetic/values verified (0x467FFFFF).
- Fix re-review: APPROVE WITH NOTES. Verified doc/code/test alignment, comment and timeout test; remaining notes are scope limits confirmed by full-file reads. No open blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 541 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
