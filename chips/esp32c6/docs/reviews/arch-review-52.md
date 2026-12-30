# Architecture review 52: C6 power-detect helpers and rf_init prefix

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_pwdet.blood` (98 lines) and `phy_rf_init.blood` (101 lines) against
verbatim ROM/libphy disassembly of `rom_pwdet_sar2_init`, `rom_en_pwdet`,
`tx_pwctrl_bg_init`, `rf_init`, the rom.phy table, and callee excerpts:

- `phy_pwdet.blood`: APPROVE, no findings. Verified CFG1 masks
  (|0x3000, &0xFFFFFDFF), CFG4=0x16A, LP_WDT+0x54 &0x1FFFFFFF|0x80000000,
  CFG0 clear bits 4/2/8 in order, CFG0|0x10000, and ROM table slots
  +0x18 rom_pwdet_sar2_init, +0x1c rom_en_pwdet, +0x20 tx_pwctrl_bg_init.
- `phy_rf_init.blood`: first pass CHANGES REQUESTED. Fixed/confirmed:
  p_4a store is internal to i2c_bbpll_set (`sb a0,0x4A`); p_196 store is
  internal to rfpll_chgp_cal (`sb a0,0x196`); Blood returns those bytes and
  stores them in `PhyRfInitState` (equivalent); tsens_read_init_new never
  reads a1 (verified); open_i2c extra delay/bound arguments documented;
  vendor indirect read a1 host arg handled by existing reviewed phy_i2c
  helpers; p_196 width (callee `lbu` of phy_param+0x196) documented; the
  non-fatal bounded SDM wait documented (returned false on C6 even when
  later steps succeeded, vendor blocks forever). Delta review: APPROVE WITH
  NOTES for `c6_phy_rf_init_prefix` only.

**OPEN HIGH GAP:** vendor `rf_init` tail-calls `set_chan_freq_hw_init(2, 4)`
(libphy phy_init.o 0xEE-0xFE). Blood does not implement that call or its
chain (`freq_reg_init`, `get_rf_freq_init_new`, `freq_i2c_data_write_new`,
`freq_get_i2c_data`, `freq_i2c_write_set_new`, PLL cap/freq tables).
`c6_phy_rf_init_prefix` is explicitly an incomplete `rf_init` prefix and
must not be used as full RF init until that tail chain lands and is reviewed.

New code:
- `phy_pwdet.blood`: `c6_phy_rom_pwdet_sar2_init`, `c6_phy_rom_en_pwdet`,
  `c6_phy_tx_pwctrl_bg_init`, fake Mmio test.
- `phy_rf_init.blood`: `PhyRfInitState` + `phy_rf_init_state_zero` +
  `c6_phy_rf_init_prefix` calling reviewed primitives in rf_init order through
  the 0x69 SAR2 check, carrying calibration bytes in state.

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 71
  passed, 0 failed.
- Hardware probe on C6 printed `RFINIT start`, `rfinit=some 4a=107 e8=36
  e9=29 ea=10 ed=12 ee=6 ef=24 f0=14 p196=120`, `cmd0=393831`,
  `cmd74=925543`, `RFINIT done panic=0`. (Probe log label predates rename;
  result is the prefix only and lacks set_chan_freq_hw_init.)
- Analog cleanup then final DeviceVerify image restored: `screen=368x448`,
  `bt_bb_init=1`, `ble_mac_tx=1`.
