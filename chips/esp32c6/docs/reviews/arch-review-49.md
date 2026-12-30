# Architecture review 49: C6 analog-I2C PHY init batch 2

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5/low`) of
`phy_i2c_init.blood` in two chunks against verbatim libphy `phy_i2c.o`
disassembly:

- Chunk A (`phy_i2c_init.blood` 1-95, `PhyInitBytes`, `bias_reg_set`,
  `i2c_bbpll_set` enable/restore, `i2c_rc_cal_set`, `filter_dcap_set`):
  APPROVE WITH NOTES. Medium item (restore branch not in excerpt) resolved by
  appending `.L9` disassembly (block 0x66 reg 4 write via `writeReg`);
  delta review verified restore and APPROVE. Doc claims for `p_4a`, `p_e9`,
  `p_196`, and `phy_i2c_init1` were checked against chunk B disassembly and
  confirmed APPROVE. Source cross-check complete.
- Chunk B (`phy_i2c_init.blood` 94-313, `phy_i2c_init1`,
  `i2c_master_cmd_mem_init`, mock, tests): APPROVE WITH NOTES. Fixes: init1
  doc records intentional early-return deviation from libphy (which ignores
  results and runs all 12 writes); test asserts all 12 writes and all 30
  command-memory words; mock maps unknown blocks out of range (sentinel 160)
  instead of aliasing bank 0; `reg()` accessor bounds-checks index/slot;
  comment corrected to 160. Source cross-check complete.

New file `phy_i2c_init.blood` adds:
- `PhyInitBytes` explicit calibration byte fields (`p_4a`, `p_e9`, `p_ea`,
  `p_ed`, `p_ee`, `p_f0`, `p_196`) in place of vendor `phy_param` globals.
- `c6_phy_bias_reg_set`: 3 masked writes to block 0x6A.
- `c6_phy_i2c_bbpll_enable` / `c6_phy_i2c_bbpll_restore`: block 0x66 reg 4
  field [3:2]=2 + readback, or write saved byte back.
- `c6_phy_i2c_rc_cal_set`: 3 masked writes to block 0x6B.
- `c6_phy_filter_dcap_set`: 18 ordered writes to block 0x67 regs 0x04..0x1F.
- `c6_phy_i2c_init1`: 12 ordered writes across blocks 0x6B, 0x62, 0x67.
- `c6_phy_i2c_master_cmd_mem_init`: 30 words at 0x600AFC00..0x600AFC74 with
  calibration bytes `(byte << 16) | low16` and `(p_f0 | 0x40)` at 0x70.
- Fake I2C/command-memory Mmio mock and 2 tests (66 total workspace tests).

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 66
  passed, 0 failed.
- Hardware probe on C6 (flashed at 0x100000): `bias=1`, `bbpll=some 107`
  (0x6B), `rc=1`, `init1=1`, `init2=1`, `dcap=1`, `cmd0=0x60267`,
  `cmd1c=0x81086B`, `cmd74=0x1F67`, `I2CINIT done panic=0`.
- Analog register side effect during probe: DeviceVerify reported
  `ble_mac_tx=0` after the probe left analog regs changed. Running
  `c6_phy_open_i2c_xpd_new(true)` power-cycled the analog blocks; final
  DeviceVerify image re-flashed boots `screen=368x448`, `bt_bb_init=1`,
  `ble_mac_tx=1`.
- Future probes that touch analog I2C registers must call
  `c6_phy_open_i2c_xpd_new(true, delay, ...)` cleanup before restoring the
  verification image.
