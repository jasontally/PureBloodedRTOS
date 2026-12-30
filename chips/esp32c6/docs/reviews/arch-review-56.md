# Architecture review 56: C6 frequency-number helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_freq_init.blood` lines 1-244 against verbatim ROM `freq_num_get_data`
and `freq_i2c_num_addr` disassembly: APPROVE WITH NOTES. No defects found.

Added to `phy_freq_init.blood`:
- `phy_freq_num_get_data(start, data, count)`: 6 iterations shifts 0..25 by
  5; reads data[start+k] only while index < count and in bounds (Bounds
  guard is an accepted safety addition over ROM).
- `c6_phy_freq_i2c_num_addr(data, count)`: D4 = (D4 & 0xFFE007FF) |
  (((((data[1]<<5)|data[0])<<11) & 0x1FF800)); D8/DC/E0 =
  freq_num_get_data(2/8/14, data, count); guarded data[0]/data[1] reads.
- Extended FreqInitMock for D8/DC/E0 and tests (including count truncation
  and count<2 cases added after review).

Review notes (fixed): doc comment D4 bits 22:11 -> bits 20:11; added tests
for count=3 truncation and count=1 (D4 field still uses data[0]/data[1],
D8/DC/E0 zero). Source cross-check complete.

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 73
  passed, 0 failed.
- Hardware probe on C6: `d4=0x20B06` (0x20800 field OR pre-existing low
  bits), `d8=0x41`, `dc=3`, `e0=0`, `panic=0`; final DeviceVerify image
  restored: `screen=368x448`, `bt_bb_init=1`, `ble_mac_tx=1`.
- Tracked open gap remains: freq_i2c_data_write_new/freq_get_i2c_data/
  freq_i2c_write_set_new, get_rf_freq_init_new/set_chan_freq_hw_init, then
  bb_init/register_chipv7_phy.
