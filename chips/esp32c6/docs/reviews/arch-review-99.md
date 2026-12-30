# Architecture review 99: C6 phy_freq_correct and chip_v7_set_chan_offset

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_freq_offset.blood` lines 1-172 against
`docs/reviews/c6-freq-offset-evidence.txt` lines 1-168 (verbatim ROM
phy_freq_correct and libphy chip_v7_set_chan_offset). Verdict APPROVE WITH
NOTES; no blocker/high/medium. Low notes: None-on-set_channel-failure is
documented Blood contract; ROM phy_param+0x20 store is returned as offset, doc
updated to say caller must persist if needed; pow=1 in set_channel is unused
for channel 1..14 switch path, doc updated. Reviewer independently verified all
six register addresses, both phy_freq_correct paths and all expected register
values, offset sign16 math, call order disable/enable AGC and helper mappings.
Unchecked by reviewer: pow argument source (now documented). Author validation:
check ok, lint 0, 119 passed.

New file `phy_freq_offset.blood`:
- Constants C6_PHY_FC_REG0/LOW_RATE/WORD0/WORD1/REG5/REG6.
- `c6_rom_phy_freq_correct(a0,a1_in)`: a0==0 reset path and a0!=0 correction
  path (a1*2, /5, thresholds 2/61/31, 0xF4240 words, REG5/REG6 masks).
- `ChanOffsetResult { offset:i16 }` and
  `c6_rom_chip_v7_set_chan_offset(arg,param_a1,param_a2,param_11c,param_51,
  delay,max_polls) -> Option<ChanOffsetResult>`.
- FreqOffMock and tests for both correction paths and offset orchestrator.
- Evidence `docs/reviews/c6-freq-offset-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 119
passed, 0 failed.
