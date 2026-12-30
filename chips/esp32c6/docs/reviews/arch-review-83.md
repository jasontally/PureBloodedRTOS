# Architecture review 83: C6 pbus_rx_dco_cal

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed all
of `phy_rx_dco_cal.blood` (lines 1-197 across rounds) against verbatim C6 ROM
`pbus_rx_dco_cal` disassembly (lines 1-213). First pass CHANGES REQUESTED
(HIGH: get_dco_comp fourth argument used initial buffer values instead of the
previous iteration's estimate; ROM reloads s11/s10 from sp+20/+24 each loop
tail; LOW: ROM writes buf2 each iteration, Blood only returned value). Fixed:
prev_i/prev_q set to current sign16 estimates on iteration 0 and previous
iteration's estimates thereafter, passed as get_dco_comp a3; doc states buf2
write timing/None behavior; added i=1000 mock test confirming 12 compensation
iterations clamp both i and q to 20 ([20,20]). Delta APPROVE WITH NOTES; mock
setter lines checked in final delta with no findings (helper bodies and
dc_iq_est formula were outside review scope, covered by their own reviews).
Author validation: check ok, lint 0, 104 passed.

New file `phy_rx_dco_cal.blood`:
- `c6_rom_pbus_rx_dco_cal(samples, buf2, delay_us_val, a3, a4, delay, max_polls)
  -> Option<[i16;2]>`: pbus_rd(1,2), popcount/threshold rules, initial and
  per-iteration force_test writes, delay, dc_iq_est, compensation via
  get_dco_comp with previous estimate, get_data_sat(v,500,20) signed16 clamp,
  12-iteration cap, final signed pair; None on bounded failure.
- RxDcoMock with set() and two tests (zero estimate -> [1,1]; i=1000 ->
  [20,20]).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 104
passed, 0 failed.
