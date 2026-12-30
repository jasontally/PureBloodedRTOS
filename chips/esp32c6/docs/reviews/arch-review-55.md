# Architecture review 55: C6 ROM rfpll set_freq path

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_freq_cal.blood` lines 1-50 against verbatim ROM `rom_rfpll_set_freq`
and `set_rfpll_freq` disassembly: APPROVE WITH NOTES. No blocker/high/medium
findings.

New file `phy_freq_cal.blood`:
- `c6_rom_rfpll_sdm_bytes(freq, band, offset)`: 32-bit truncation before
  signed offset<<20 / 1000, wrapping add of freq<<20, unsigned divide by
  78/96/120 (band 1/2/other), +0xFF000000, 5-byte LSB-first pack.
- `c6_rom_set_rfpll_freq(band, freq, offset, delay_us, max_polls)`:
  clears PLL reg 0x0B bit6, computes and writes SDM bytes, restarts PLL
  calibration, waits lock (100 x 20us), runs PLL cap init calibration via
  already-reviewed phy_rfpll.blood primitives; returns false on any failed
  step (documented stricter than ROM ignoring results).
- Test vectors for bands 1/2/3 and offset -1000/+1000.

Notes (low/non-blocking): `freq << 20u32` shift-wrap semantics on values
above 0xFFF not explicitly checked (current caller uses 0x985 < 0xFFF);
mask helper a1=1 host arg is handled by previously reviewed phy_i2c.blood
API; wait_rfpll_cal_end delay mapping is existing reviewed primitive; only
test vector b1 was hand-recomputed by reviewer, other vectors matched by
emulation/probe.

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 73
  passed, 0 failed.
- Hardware probe on C6: `c6_rom_set_rfpll_freq(1, 0x985, 0, ...)` returned
  `setpll=1`, `panic=0`; analog cleanup then final DeviceVerify image
  restored: `screen=368x448`, `bt_bb_init=1`, `ble_mac_tx=1`.
- Tracked open gap remains: `set_chan_freq_hw_init` tail,
  `get_rf_freq_init_new`, `freq_i2c_data_write_new`, `freq_get_i2c_data`,
  `freq_i2c_write_set_new`, then `bb_init`/`register_chipv7_phy`.
