# Architecture review 51: C6 PHY RC calibration

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_rc_cal.blood` lines 1-199 against complete ROM/libphy disassembly
(`get_rc_dout`, `get_data_sat`, `rc_cal_new`, `rc_cal_init`): first pass
APPROVE WITH NOTES with one MEDIUM (early returns in `get_rc_dout` skipped
the 0x61/0x6B clear writes that ROM always performs) and low notes (zero
divisor trap in public `c6_phy_rc_cal_new`, caller-owned done flag, test
gaps). Fixes: `get_rc_dout` attempts all setup writes, always delays/reads,
always attempts both clear writes, then returns `.None` if any access
failed; `rc_cal_new` returns `.Failed` for zero counts/targets before bus
work; tests cover zero divisor, `already_done` no-bus path, and signed
16-bit extension. Delta review APPROVE WITH NOTES; remaining LOW doc note
on zero-divisor/caller-flag added after delta. Source cross-check complete
for the file against `/tmp/c6_ref_rccal.txt`.

New file `phy_rc_cal.blood` adds:
- `phy_get_data_sat(v, upper, lower)` signed clamp and `rc_sign_extend16`.
- `c6_phy_get_rc_dout`: block 0x61 reg 8 bit2 mask, block 0x6B reg 0x0D
  bits0/1 pulse, 100 us delay, read block 0x6B reg 0x0E[5:0], clear masks.
- `c6_phy_rc_cal_new`: dout raw stored in e8 clamped to 40 for scaling;
  e9/ea `(sp*82)/(counts*10)-8` clamped [2, cal[0]/cal[1]]; ed..f0
  `(sp*820)/(targets*104)-8` clamped [0, cal[2+(i&1)]]; returns
  `RcCalResult` enum (AlreadyDone/Done/Failed) instead of writing phy_param
  globals; caller sets done flag bit23 at phy_param+0xA4.
- `c6_phy_rc_cal_init`: fixed tables cal=[0x28,0x14,0x1E,0x14],
  counts=[0x14,0x28], targets=[0x24,0x32,0x16,0x20].
- Fake I2C mock and 2 tests (70 total workspace tests).

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 70
  passed, 0 failed.
- Hardware probe on C6: `dout=63`, `cal=63 31 11 13 7 26 15`, `panic=0`
  (raw >40 clamped to 40 for scaling, matches expected math).
- Analog power-cycle cleanup then final DeviceVerify image restored:
  `screen=368x448`, `bt_bb_init=1`, `ble_mac_tx=1`.
