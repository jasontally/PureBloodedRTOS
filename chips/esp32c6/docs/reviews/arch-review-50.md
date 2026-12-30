# Architecture review 50: C6 PHY bring-up batch 3 (pbus, SAR2, RF PLL CHGP)

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5/low`) of
`phy_bringup.blood` in two chunks against verbatim libphy/ROM disassembly and
the ROM rom.phy function table (0x4087f954), plus reviewed `phy_i2c.blood`
host/master selection excerpt:

- Chunk A (`phy_bringup.blood` 1-125, constants,
  `c6_phy_i2c_sar2_init_code`, `c6_phy_pbus_force_mode`,
  `c6_phy_pbus_force_test`, `c6_phy_pbus_clear_reg`,
  `c6_phy_rfpll_chgp_cal`): APPROVE WITH NOTES after follow-up. Verified:
  g_phyFuns+0x74 = rom_pbus_force_test, +0x68 = rom_pbus_force_mode;
  pbus_debugmode/workmode wrappers call +0x68 with a0=1/0; +0x50/+0x58/+0x5c/
  +0x60 map to readReg/writeReg/readMask/writeMask matching phy_i2c.blood's
  two-argument helper API. Low notes fixed: max_polls=0 still checks status
  once; timeout log omission and stricter I2C failure returns documented.
- Chunk B (`phy_bringup.blood` 110-296, mocks/tests): first pass CHANGES
  REQUESTED with one HIGH (RFPLL expected values) and medium/low mock notes.
  HIGH refuted after reading function bodies: reg 0x0E field [4:0] (0 and 31)
  is used, not the whole byte; (0*7)/6+9 = 9 plus bits 5/6 = 0x69, and
  (31*7)/6+9 = 45 clamped to 31 = 0x1F plus bits 5/6 = 0x7F. Medium fixed:
  mock `reg()` returns force-status register; low fixed: unused delay
  counters removed. Delta review APPROVE WITH NOTES (no blocker/high/medium).

New file `phy_bringup.blood` adds:
- `c6_phy_i2c_sar2_init_code(code)` from ROM i2c_sar2_init_code (block 0x69
  reg 4 low nibble = code>>8, then reg 3 = code low byte).
- `c6_phy_pbus_force_mode(debug)` from phy_pbus.o ram_pbus_force_mode
  (debug/work mode bits, SYSCON CLK_CONF1[1] gated top-reg 0x2C sequence).
- `c6_phy_pbus_force_test(a0,a1,a2,max_polls)` from ROM rom_pbus_force_test
  (bounded status poll, clears test bit 1).
- `c6_phy_pbus_clear_reg(delay_us,max_polls)` from phy_pbus.o pbus_clear_reg
  (12 ordered (field,bit,value) calls around debug/work mode).
- `c6_phy_rfpll_chgp_cal(delay_us,max_polls)` from phy_rfpll.o
  rfpll_chgp_cal (PLL reg 0xF masks/pulse, 100x20us reg 0xE bit7 poll,
  (v*7)/6+9 capped at 31, write reg 0xF[4:0], return reg 0xF byte).
- Fake pbus/I2C mocks and 2 tests (68 total workspace tests).

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 68
  passed, 0 failed.
- Hardware probe on C6 (flashed at 0x100000): `pbus=1 sar2=1 chgp=some 120`
  (0x78), `BRINGUP done panic=0`; `0904=0x5FFB400C`, `090C=0x7EF87FFF`.
- Probe called `c6_phy_open_i2c_xpd_new(true, ...)` before and after analog
  writes. Final DeviceVerify image restored and boots `screen=368x448`,
  `bt_bb_init=1`, `ble_mac_tx=1`.
