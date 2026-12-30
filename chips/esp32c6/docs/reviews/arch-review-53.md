# Architecture review 53: C6 frequency-register init helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_freq_init.blood` (145 lines) and the `phy_freq.blood` deletion against
verbatim libphy phy_hw_freq.o disassembly (`freq_reg_init`,
`freq_i2c_mem_write_new`, `read_rf_freq_mem_new`):

- First pass CHANGES REQUESTED with two HIGH findings (tests encoded the same
  mistakes): (F1) `freq_reg_init` field mask was `0x1FE0_0000` instead of
  `0x01FE_0000` (asm `lui a0,0x1fe0`); (F2) `freq_i2c_mem_write_new` cleared
  bit 19 (`0xFFF7_FFFF`) instead of bit 15 (`0xFFFF_7FFF`) after setting
  bit 15. Fixed: masks, doc, and test expectations corrected (`0x0284_0000`
  for a0=2,a1=4,param0; `0x0000_0120` for mem write). Delta review APPROVE
  with no findings; source cross-check complete for changed regions.

New file `phy_freq_init.blood`:
- `c6_phy_freq_reg_init(a0, a1, param_19b)`: full libphy `freq_reg_init`
  (C0 init mask/OR, param 0x19B override a0=0/a1=2, field bits17..24,
  D4 mask/0x300, C8=0x19800249, CC=0x25824E50). Reuses
  `phy_freq_reg_init_value` and replaces the old partial no-arg
  `c6_phy_freq_reg_init()` in `phy_freq.blood`.
- `c6_phy_freq_i2c_mem_write_new(a0,a1,a2)`: C0 field bits13..4, D0 writer,
  bit15 set/clear pulse.
- `c6_phy_read_rf_freq_mem_new(a0,a1)`: C0 field, D4[1:0], C4 bit0 pulse,
  return E4.
- Fake Mmio mock and test (72 total workspace tests).

Tracked open gap from arch-review-52 remains: `set_chan_freq_hw_init`,
`get_rf_freq_init_new`, `freq_i2c_data_write_new`, `freq_get_i2c_data`,
`freq_i2c_write_set_new` and ROM PLL cap/freq helpers are not yet ported.

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 72
  passed, 0 failed.
- Hardware probe on C6: `c0=0x42840120`, `c8=0x19800249`, `cc=0x25824E50`,
  `d4=0x306`, `wd0=0x06000345`, `wc0=0x42840120`, `rd=0x384`, `panic=0`.
- Final DeviceVerify image restored: `screen=368x448`, `bt_bb_init=1`,
  `ble_mac_tx=1`.
