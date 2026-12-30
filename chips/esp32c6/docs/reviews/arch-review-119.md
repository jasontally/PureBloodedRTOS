# Architecture review 119: C6 pbus_rx_dco_cal_1step_new

Two fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`)
reviewed `phy_pbus_1step.blood` in overlapping chunks against
docs/reviews/c6-pbus-1step-evidence.txt (verbatim libphy
pbus_rx_dco_cal_1step_new disassembly, blank lines stripped).

Chunk A (source lines 1-162, evidence lines 1-359 offsets 0x0-0x2b6):
APPROVE WITH NOTES; no blocker/high/medium. Low notes: buf store order
relative to force_test(2) has no effect; do_print accepted unused while
vendor gate is phy_param+0x10 bit3 and debug block pbus_rd reads omitted
(documented); abs_temp(est_q) call at 0x1b8 discarded by vendor omitted
(pure helper); rxdc call explicit p1a2/param_1a4 mapping belongs to
arch-review-118. Verified helpers, pc popcount, mode1 max_iter/s10/threshold/
shift, loop top, mode1 delay/rxdc, threshold/truncation and fallback order,
mode2 clamp.

Chunk B (source lines 1-42 and 160-309, evidence lines 340-584 offsets
0x28a-0x46c): APPROVE WITH NOTES; no blocker/high/medium. Low notes:
saved_i16 store and a0_sel origin are in chunk A (verified by A); test
arithmetic/status counts not re-derived (author run). Verified convergence
condition, adjust formulas (i zext saved, q signed cur), clamp [0,511],
iteration u8 bound, exhausted non-mode1 restore, final clamp/force_test,
Some/None and mock status counting.

New file `phy_pbus_1step.blood`:
- `c6_phy_pbus_rx_dco_cal_1step_new(a0_sel, mode, samples, buf_in,
  param_1a2_in, param_1a4, do_print, delay_us, max_polls) ->
  Option<PbusRxDco1StepResult>`
- helpers p1_sign16, p1_fallback_i/q
- Pbus1Mock and mode1/mode2 path tests (139 tests total).
- Evidence docs/reviews/c6-pbus-1step-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 139
passed, 0 failed.
