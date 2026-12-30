# Architecture review 124: C6 txdc_cal_pwdet

Two fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`)
reviewed `phy_txdc_pwdet.blood` in chunks against
docs/reviews/c6-txdc-pwdet-evidence.txt (verbatim libphy txdc_cal_pwdet).

Chunk A (source 1-180 + evidence 1-401): APPROVE WITH NOTES; no blocker/high/
medium/low findings in function. Notes: vendor writes in place vs Blood returns
Option<[u16;2]> (inputs read before final writes; caller adaptation checked in
init); meas index guard unreachable/harmless; signed `/` assumed trunc toward
zero (matches ROM div, existing Blood convention). Verified vals init
[buf0,buf1,256,256], per-pass reset/loop, search convergence/decrement rules,
positive then negative 50-sample sweeps with break rule, shared count/meas,
post-search min propagation loop, t3/t4/t0, scan update and midpoint formula,
final pbus_set_dco, debug prints omitted.

Chunk B (source 1-40 + 178-243): APPROVE WITH NOTES; mock registers/safe
unmapped reads verified for zero-tone trace, output [1,1] trace accepted; low
notes: unused mock polls/ready_after dead fields, TONE_CFG0 unmapped returns0
safe. Author validation reproduced check ok, lint0, 143 passed.

New file `phy_txdc_pwdet.blood`:
- `c6_rom_txdc_cal_pwdet(buf_in:[u16;2], do_print, delay_us, max_polls) ->
  Option<[u16;2]>`
- TxdcPwdetMock + constant zero-tone test ([1,1]).
- Evidence docs/reviews/c6-txdc-pwdet-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 143
passed, 0 failed.
