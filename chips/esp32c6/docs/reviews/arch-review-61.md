# Architecture review 61: C6 phy_rx_table_init and AGC/wifi helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_rx_init.blood` against verbatim ROM `enable_agc`/`disable_agc` and
libphy `phy_wifi_enable_set`/`phy_rx_table_init` disassembly: first pass
CHANGES REQUESTED (HIGH: vendor stores phy_param+0x120 halfword 0x4F4F;
Blood passes 0x4F/0x4F explicitly to c6_phy_reg_init; MEDIUM: arg mapping and
no rx_table_init test). Fixed/confirmed with phy_reg_init.blood signature and
reference: c6_phy_reg_init reads those bytes as explicit u8 args, returns bool
true, vendor return ignored. Extended RxInitMock to record gain mem/ctrl
writes and test full c6_phy_rx_table_init (79 writes, last CTRL 0xA7000 for
index 78, mem args, final AGC bit clears). Delta review APPROVE WITH NOTES;
low duplicate last_a3 field removed after delta.

New file `phy_rx_init.blood`:
- `c6_phy_disable_agc`: OR bit29 of 0x600A7030.
- `c6_phy_enable_agc`: clear bit29 of 0x600A7030; set then clear bit23 of
  0x600A702C.
- `c6_phy_wifi_enable_set(enable)`: set/clear bit1 of 0x600A981C.
- `c6_phy_rx_table_init`: 79 x c6_phy_write_gain_mem_new(0x40200000,
  0x10080, 0, index), c6_phy_reg_init(0x4F,0x4F) (vendor stores halfword
  0x4F4F at phy_param+0x120), c6_phy_enable_agc.
- RxInitMock and tests covering AGC/wifi masks and full rx_table_init loop
  (77 total workspace tests).

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 77
  passed, 0 failed.
- Hardware probe on C6: `rf=1`, `rxtable=1`, `r2c=843075582`,
  `r30=3284510453`, `gain=159744`, `panic=0`; analog cleanup then final
  DeviceVerify image restored: `screen=368x448`, `bt_bb_init=1`,
  `ble_mac_tx=1`.
- Remaining bb_init helpers: txdc_cal_init_new, pwdet_code_cal,
  tx_cap_init_loop, tsens_temp_read_new, tx_pwctrl_init_new,
  txdc_cal_pwdet_init, txiq_cal_init_new, bt_tx_gain_init, set_pbus_mem,
  rxiq_cal_init, phy_check_rx_sat, set_rx_gain_table, chip_v7_set_chan.
