# Architecture review 65: C6 ROM calibration leaf helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_cal_leaves.blood` against verbatim ROM disassembly of `abs_temp`,
`bt_bb_to_index`, `set_rxclk_en`, `txiq_set_reg`, `rxiq_set_reg`, and
`get_data_sat`: APPROVE WITH NOTES. All addresses, LUI/masks, ±31/±63 clamp
ranges and argument order to `phy_get_data_sat`, field/clear masks, and
sign-extended low-byte returns matched. Low notes fixed: added `i32::MIN`
abs wrapping test and negative small-range `txiq`/`rxiq` cases. Notes
recorded: `C6_PHY_PBUS_FORCE_STATUS_REG` definition in `phy_bringup.blood`
(0x600A0910) and `phy_get_data_sat` definition in `phy_rc_cal.blood` were
outside the reviewer's read scope.

New file `phy_cal_leaves.blood`:
- `c6_rom_abs_temp(v)`: arithmetic-shift/XOR/wrapping-subtract abs.
- `c6_rom_bt_bb_to_index(gain)`: 128->1, 256->2, else 0.
- `c6_rom_set_rxclk_en(enable)`: RMW 0x600A0910 mask 0xFFFF3FFF, set
  0x0000C000 when enabled.
- `c6_rom_txiq_set_reg(v, small_range)`: clamp ±31/±63 via
  `phy_get_data_sat`; RMW 0x600A0450 low 6 bits (small) or bits 6..12
  (mask 0xFFFFE03F, field 0x1FC0); returns sign-extended low byte.
- `c6_rom_rxiq_set_reg(v, small_range)`: clamp ±31/±63; RMW 0x600A0450
  bits 16..21 (mask 0xFFC0FFFF, field 0x003F0000) or bits 22..28
  (mask 0xE03FFFFF, field 0x1FC00000); returns sign-extended low byte.
- CalLeafMock fake Mmio and tests (83 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 83
passed, 0 failed.
