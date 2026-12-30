# Architecture review 60: C6 phy_reg_init and ROM helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_reg_init.blood` lines 1-197 against verbatim libphy `phy_reg_init` and
ROM `iq_corr_enable`, `wifi_agc_sat_gain`, `bb_wdg_cfg`, `phy_ant_init`,
`mac_enable_bb` disassembly: APPROVE WITH NOTES. All addresses, masks,
RMW/write order, argument mapping (p_121->a0, p_120->a1), 0x81825 constant,
call order and test values matched. Medium note: vendor sets a0=1 before
tail-calling mac_enable_bb and returns 1, while Blood returned unit; fixed by
returning bool true from `c6_phy_reg_init` and documenting it. Note: tests
cover the five ROM helpers but not `c6_phy_reg_init` call sequence (hardware
probe covers orchestration); tracked as testing gap.

New file `phy_reg_init.blood`:
- `c6_phy_iq_corr_enable`: OR 0x60006000 into 0x600A0450.
- `c6_phy_wifi_agc_sat_gain(a0)`: write a0 to 0x600A7064 and 0x600A7114.
- `c6_phy_bb_wdg_cfg`: RMW 0x600A7C3C (&0xBFFF0000)|0x400000AA, set bit31
  of 0x600A7C40.
- `c6_phy_ant_init`: RMW masks on 0x600A711C/0x600A7030/0x600A7120.
- `c6_phy_mac_enable_bb`: RMW 0x600A981C OR bit28, clear bit1, set bit1.
- `c6_phy_reg_init(p_121,p_120) -> bool`: vendor ordered calls to
  reg_set_new, iq_corr_enable, agc_reg_init_new(p_121,p_120),
  wifi_agc_sat_gain(0x81825), bb_reg_init_new, bb_wdg_cfg,
  tx_paon_set_new, rx_11b_opt(true), tx_pwctrl_bg_init,
  noise_floor_auto_set, phy_ant_init, bt_filter_reg_new, mac_enable_bb;
  returns true.
- Fake Mmio mock and mask/write tests (76 total workspace tests).

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 76
  passed, 0 failed.
- Hardware probe on C6: `rf=1`, `reginit=1`, `iq=3758153728`,
  `agc=530469` (0x81825), `ant1=3284510453`, `panic=0`; analog cleanup then
  final DeviceVerify image restored: `screen=368x448`, `bt_bb_init=1`,
  `ble_mac_tx=1`.
- Remaining bb_init helpers: txdc_cal_init_new, pwdet_code_cal,
  tx_cap_init_loop, tsens_temp_read_new, tx_pwctrl_init_new,
  txdc_cal_pwdet_init, txiq_cal_init_new, bt_tx_gain_init, set_pbus_mem,
  rxiq_cal_init, phy_rx_table_init, rfrx_sat_rst, phy_check_rx_sat,
  set_rx_gain_table, chip_v7_set_chan, phy_wifi_enable_set.
