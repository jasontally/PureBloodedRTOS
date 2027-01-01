# Architecture review 52 — ESP32-S3 rom_chan_to_freq and set_channel_rfpll_freq

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two chunks.

Files read: chips/esp32s3/phy_rfpll.blood 1-545 (chunks 1-280, 281-545); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Chunk A: APPROVE WITH NOTES. Verified rom_chan_to_freq channel14=0x9B4, invalid=0x96C, channels1..13=0x96C+5*(ch-1); set_channel_rfpll_freq bit5 clear calls set_rf_freq_offset(band,freq,offset), bit5 set computes (freq-0x960)&0xff and calls set_chan_freq_sw_start with band as flag. Scope notes: helper signatures outside chunk (already reviewed in arch-review-47/51).
- Chunk B: APPROVE WITH NOTES. Verified mock reset clears new frequency fields, set_freq/get_freq assert unknown addresses, flag-clear SDM regs 48/102/102; note expected value cross-check belongs to chunk A (function tests pass; values derived from chunk A and prior helpers). No blocker/high findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 522 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
