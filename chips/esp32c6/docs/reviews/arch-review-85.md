# Architecture review 85: C6 phy_force_rx_gain_trig and phy_check_rx_sat

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rx_sat.blood` lines 1-126 against `docs/reviews/c6-rx-sat-evidence.txt`
lines 1-140 (verbatim libphy phy_force_rx_gain_trig and phy_check_rx_sat
disassembly and rodata), plus helper mappings in phy_bringup.blood,
phy_pbus_init.blood, and c6-rfcal-callee-evidence.txt. First pass CHANGES
REQUESTED: HIGH that pbus_set_dco call used [1,1,1,1] instead of [0x0100;4].
Fixed to [256u16;4] and doc updated; delta APPROVE WITH NOTES, no
blocker/high/medium. Low notes: doc line length; test does not assert DCO
write values (mock stores last force-test value; could assert 0x1400C final
state) - not required. Reviewer checked force_rx_gain_trig bit0 early return,
0x46000000/0x00800000/1us/0xFF7FFFFF sequence; check_rx_sat debug mode,
xpd_rx_on(0,param_2), pbus_set_dco [256;4], trigger, 5us, 100 samples
(reg>>12)&0x7F >69 wrapping u16 counter, detected=count!=0, work-mode exit,
None on bounded failure; mock tests 70<<12 true and 69<<12 false. Lines 61-126
were read in first full round; delta re-read 20-60 only (changed lines 22/32).
Author validation: check ok, lint 0, 106 passed.

New file `phy_rx_sat.blood`:
- `c6_phy_force_rx_gain_trig(delay_us)`
- `c6_phy_check_rx_sat(param_2, delay_us, max_polls) -> Option<bool>`
- RxSatMock with sat setter and true/false tests.
- Durable evidence `docs/reviews/c6-rx-sat-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 106
passed, 0 failed.
