# Architecture review 77: C6 TX IQ cover loop

Fresh Claude Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`) of
`phy_txiq_cover.blood` against verbatim libphy `txiq_cover_new` disassembly:
APPROVE WITH NOTES, no blocker/high/medium findings. Delta max(0,sign8(a0-12)),
7 iterations, txiq_set_reg order, first/second mis_pwr args, coef formulas
(two shifts/divs and sign8), iterations 0..2 subtract zero-extended coefficient
updates, iterations 3..6 accumulate and i==6 quarter adjustment, final
set_reg and signed byte output all matched. Notes: helper semantics and mock
read values outside file not re-read; test expected [0,0] confirmed by passing
run (98/98) not hand-derived.

New file `phy_txiq_cover.blood`:
- `c6_rom_txiq_cover_new(a0,a1,ref_a,ref_b,delay,max_polls) -> Option<[i16;2]>`:
  full 7-iteration IQ cover loop using txiq_set_reg/txiq_get_mis_pwr;
  explicit refs/delay/polls, None timeout, debug prints omitted (documented).
- TxiqCoverMock and zero-error path test (98 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 98
passed, 0 failed.
