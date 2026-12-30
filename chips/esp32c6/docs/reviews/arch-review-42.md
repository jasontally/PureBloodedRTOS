# Architecture review 42: ROM channel mapping and calibration interpolation

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Notes: >0xF9B4 branch,
underflow input, negative sign-extension, short-table return and channel 0 are
untested edge cases; reviewer checked positive/negative table interpolation
and boundary math by hand and noted ROM bytes not compared directly. Accepted
as pure math helpers for channel calibration tables (actual RF PLL path still
requires ROM I2C/calibration port).

Changes:
- `phy_freq.blood`: pure-Blood `phy_mhz_to_ieee` (ROM mhz2ieee) and
  `phy_chan_cal_interp` (ROM rom_set_chan_cal_interp, signed-byte linear
  interpolation over channels 1..6 and 6..11); tests for channel mapping
  1/6/13/14 and positive/negative calibration tables.

Evidence:
- `blood-dev-new test --frozen`: 50/50 passed; check ok; lint 0 findings.
