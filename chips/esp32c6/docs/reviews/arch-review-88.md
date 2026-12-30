# Architecture review 88: C6 set_freq_i2c and phy_i2c_master_mem_txcap

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_chan_helpers.blood` lines 1-127 and `docs/reviews/c6-chan-helpers-evidence.txt`
lines 1-146 (verbatim libphy set_freq_i2c and phy_i2c_master_mem_txcap plus ROM
readReg/writeReg_Mask heads). Verdict: APPROVE WITH NOTES; no blocker, high,
medium, or low defects. Verified temp sign16 selection (>54->7, <0->5, else 8),
channel >0x9A6 -> 5, write block 0x6B reg7 [3:0] mapping, mem_txcap
read block0x6B reg2 -> (v<<16)|0x26B stored at 0x600AFC04, and mock/test
expected commands 0x0507076B / 0x0012026B. Reviewer ran validation: check ok,
lint 0, 109 passed. Documented Blood addition: bounded failures return false
without write (ROM ignores); helper bodies for I2C mask and tsens read were
outside this file's range (previously reviewed: phy_i2c/phy_tsens_temp).

New file `phy_chan_helpers.blood`:
- `C6_PHY_I2C_MEM_TXCAP_REG = 0x600AFC04`
- `phy_set_freq_i2c_value(temp, channel)` and
  `c6_phy_set_freq_i2c(channel, max_polls) -> bool`
- `c6_phy_i2c_master_mem_txcap(max_polls) -> bool`
- ChanHelpMock and test.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 109
passed, 0 failed.
