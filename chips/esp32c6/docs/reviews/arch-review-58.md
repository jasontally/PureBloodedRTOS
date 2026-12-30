# Architecture review 58: C6 get_rf_freq_init_new and set_chan_freq_hw_init

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_freq_rf.blood` (final 101 lines) against verbatim libphy
`get_rf_freq_init_new` and `set_chan_freq_hw_init` disassembly:

- First pass CHANGES REQUESTED: HIGH per-iteration C8/CC reads in
  `get_rf_freq_init_new` loop (reviewer could not see helper body); MEDIUM
  index should be truncated with zext.b before `wr_rf_freq_mem_new`; LOW doc
  notes for param_19b source and stricter skip of final write.
- Fixed: index truncated `idx8 = index & 0xFF`; docs updated; verified
  `c6_phy_wr_rf_freq_mem_new` needs CC (C8 unused for a0=2), so final code
  reads only CC per iteration and passes 0 for C8 with comment.
- Delta review APPROVE WITH NOTES: only remaining MEDIUM was the now-removed
  extra C8 read (fixed after delta; tests rerun). Source cross-check complete
  for the file; helper bodies from prior arch-reviews.

New file `phy_freq_rf.blood`:
- `FreqInitResult` enum (AlreadyDone/Done/Failed).
- `c6_phy_rf_table_word0(byte0, sat, s3)` and `c6_phy_rf_table_word1(bytes)`
  packing helpers matching get_rf_freq_init_new word layout.
- `c6_phy_get_rf_freq_init_new(entry_count, offset, param51, already_done,
  delay_us, max_polls)`: early return when flag bit5 set; write_pll_cap(200),
  I2C mask reg events, set_rfpll_freq at 0x985/0x960/0x9A0 with param51 band,
  cap reads s4/cap2, signed s10 diff, loop 0..entry_count-1 computing
  0x960+index freq, signed /64 interpolation clipped [0,511], word pack,
  C8=0/CC read for wr_rf_freq_mem_new per entry; Done lets caller set bit5.
- `c6_phy_set_chan_freq_hw_init(a0, a1, param_19b, param51,
  freq_already_done, delay_us, max_polls)`: freq_reg_init then
  get_rf_freq_init_new(0x55,0) then freq_i2c_data_write_new; returns false and
  skips final write on failure (documented stricter than ROM).
- Word packing test (75 total workspace tests).

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 75
  passed, 0 failed.
- Hardware probe on C6: `c6_phy_set_chan_freq_hw_init(2,4,0,0,false,...)`
  returned `freqrf=1`, `c0=0x42840060`, `d4=0x52306`, `d8=0x4944001`,
  `panic=0`; analog cleanup then final DeviceVerify image restored:
  `screen=368x448`, `bt_bb_init=1`, `ble_mac_tx=1`.
- Open work now: wire `c6_phy_set_chan_freq_hw_init` tail into
  `c6_phy_rf_init` (replace prefix naming), then `bb_init` and
  `register_chipv7_phy`; DeviceVerify integration after.
