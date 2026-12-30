# Architecture review 57: C6 frequency-I2C gather/write chain

Three fresh Haiku 5.5 review sessions (`opencode-go/claude-haiku-5-5/low`) of
`phy_freq_i2c.blood` (final 306 lines) against verbatim libphy
`freq_i2c_data_write_new`, `freq_get_i2c_data` (+ jump table relocations) and
`freq_i2c_write_set_new` disassembly:

1. `c6_phy_freq_get_i2c_data` (lines 1-71): APPROVE WITH NOTES. All I2C
   write/read order, derived values s7/s3/or4/packed, accumulators
   a5v=0x20/a4v=0x10/a6v=0, all ten a/b/c/d entries, count handling and doc
   verified. Info note: document cap at 10 (applied).
2. `c6_phy_freq_i2c_write_set_new` + `c6_phy_freq_i2c_data_write_new`
   (lines 65-115): conditional APPROVE WITH NOTES; medium item (C8/CC read
   outside callee vs Blood pure helper taking them) closed by reading
   `phy_freq_init.blood` `phy_get_freq_mem_param` and ROM callee disassembly.
   Final APPROVE WITH NOTES. Noted: caller reads both C8/CC each iteration vs
   ROM reading only the selected one (same values, extra harmless read);
   loop clamps to 10; data_write_new returns false on gather failure (stricter,
   documented).
3. Mock/tests (lines 110-306): first pass CHANGES REQUESTED due to unchecked
   helper bodies and inconsistent mock get/set kind numbering. Fixed mock
   numbering (kinds 0..7 = direct regs C0/C8/CC/D0/D4/D8/DC/E0, 8..10 seed
   I2C 0x62/0x0B, 0x63/0, 0x67/3), updated tests, and supplied helper bodies.
   Delta APPROVE WITH NOTES: mock numbering consistent, test expectations
   recomputed by hand and match, busy path verified through phy_i2c.blood.
   Remaining unchecked items (freq_i2c_mem_write_new body/constants/num_addr)
   were already reviewed in arch-review-53 and arch-review-56.

New file `phy_freq_i2c.blood`:
- `FreqI2cTables` arrays a/b/c/d + `freq_i2c_tables_zero`.
- `c6_phy_freq_get_i2c_data(count, max_polls) -> Option<FreqI2cTables>`:
  mask/read block 0x62/0x63/0x67, fill ten entries (count capped at 10).
- `c6_phy_freq_i2c_write_set_new(tables, count)`: high-nibble 0 three writes
  cmd 7, high=1 one write cmd 7, other one write cmd 3, num byte rule
  low/low+1/low+4, final freq_i2c_num_addr(num,count).
- `c6_phy_freq_i2c_data_write_new(max_polls) -> bool` wrapper.
- FreqI2c mock and test covering tables, all three write branches, busy fail.

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 74
  passed, 0 failed.
- Hardware probe on C6: `freqi2c=1`, panic=0; analog cleanup then final
  DeviceVerify image restored: `screen=368x448`, `bt_bb_init=1`,
  `ble_mac_tx=1`.
- Tracked open gap remains: `get_rf_freq_init_new`/`set_chan_freq_hw_init`,
  wiring the rf_init prefix tail, then `bb_init`/`register_chipv7_phy`.
