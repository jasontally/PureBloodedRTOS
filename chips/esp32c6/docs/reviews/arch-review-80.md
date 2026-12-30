# Architecture review 80: C6 txiq_cal_init_new

Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`) of `phy_txiq_init.blood`
against verbatim libphy `txiq_cal_init_new` disassembly: first pass CHANGES
REQUESTED (HIGH: get_data_sat upper bound 80 vs ROM 120; MEDIUM: rfcal
parameter order unverified; LOW flags OR note). Fixed upper bound 120i32 and
doc; confirmed rfcal signature order (txcal_dco, dco_in,...) with dco_a8 both
calls; delta APPROVE WITH NOTES. Low doc wording fixed ("zeroed stack buffer
as dco_in"). Callee `ram_txcal_debuge_mode` reads phy_param+0x12/+0xA8 itself
and rfcal never writes phy_param+0xA4 (evidence in
docs/reviews/c6-rfcal-callee-evidence.txt and arch-review-79; recorded as
settled callee check). Reviewer notes not re-running final validation (check
ok, lint 0, 101 passed by author).

New file `phy_txiq_init.blood`:
- `TxiqCalInitResult` and `c6_rom_txiq_cal_init_new(flags,param_18,param_12,
  param_2b,param_e,param_2,dco_a8,ref_a,ref_b,delay,max_polls)`:
  bit14 skip; signed param_18; first rfcal mode0 (dco_a8 both roles,
  a3=128, out d0); second clamp get_data_sat(max(0,s1)-20,120,0) sign8 as a4,
  rfcal mode2 (txcal_dco dco_a8, zero dco_in, a3=128, out e6); flags |0x4000;
  ok only if both bounded calls Some.
- TxiqInitMock and tests for mode0+mode2 and skip path (101 tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 101
passed, 0 failed.
