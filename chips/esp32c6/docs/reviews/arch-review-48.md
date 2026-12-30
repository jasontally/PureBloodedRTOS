# Architecture review 48: C6 PHY init primitives (rf_init first batch)

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5/low`) of
`phy_init.blood` in two chunks against verbatim libphy/ROM disassembly and
IDF C6 register headers:

- Chunk A (`phy_init.blood` 1-140, `i2c_clk_sel`, `wait_i2c_sdm_stable`,
  `open_i2c_xpd_new`, `i2cmst_reg_init`, `phy_bbpll_cal`): first pass
  CHANGES REQUESTED (one HIGH: `c6_phy_open_i2c_xpd_new` did not fall through
  into the common tail that ORs PMU_RF_PWC[31:28] / PMU_IMM_HP_CK_POWER[28]
  for both paths; two MEDIUM: IMM mask comment and read-arg doc). Fixed:
  both paths now run the tail; comment/doc corrected. Delta review APPROVE
  WITH NOTES (LOW: document bool return; applied). Source cross-check
  complete for the chunk against `/tmp/c6_ref_phyinit_a.txt`.
- Chunk B (`phy_init.blood` 141-417, `pwdet_reg_init_new`, tsens init/power,
  `fe_reg_init`, `i2c_master_reset`, mock and tests): first pass APPROVE WITH
  NOTES (MEDIUM: 0x5c header name is TSENS_CTRL2, renamed; LOW: add timeout
  tests, assert open result, sentinel index). Delta review APPROVE WITH NOTES
  (LOW: comment "status" -> CTRL2; applied). Source cross-check complete for
  the chunk against `/tmp/c6_ref_phyinit_b.txt`.

New file `phy_init.blood` ports register-level C6 PHY bring-up helpers from
`libphy.a` (phy_i2c.o, phy_reg.o, phy_pwdet.o, phy_tsens.o, phy_init.o) and
ROM `rom.phy` functions used by `rf_init`: I2C clock select, I2C master
reset, analog I2C power-up (`open_i2c_xpd_new`), BB PLL power, power-detect
register init, temperature-sensor init/power, and front-end register init.
No vendor code is linked or called.

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 64
  passed, 0 failed (13 test functions, 2 new tests: pure masks and fake-Mmio
  sequences including bounded-timeout paths).
- Hardware probe on C6 (built with these functions, flashed at 0x100000):
  `PHYINIT done panic=0`; readbacks `i2c 818=0x2900E448 824/828/82c=0x84`,
  `pwdet 810=0x280508 814=0xB45C008 818=0xF0F0FFFF 820=0xAAAA`,
  `tsens 6088=0x400000 e058=0x418000`, `fe 914=0x100000 468=0 410=0xA0000000
  414=0xC8007`, `master_reset=1`, `xpd 154=0xFC000000`. `c6_phy_wait_i2c_sdm_stable`
  returned false in this probe (not verified stable on hardware; no claim
  made).
- Final DeviceVerify image restored and booted: `screen=368x448`,
  `ble_mac_tx=1`.
