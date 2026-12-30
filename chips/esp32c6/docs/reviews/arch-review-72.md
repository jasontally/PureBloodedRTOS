# Architecture review 72: C6 DC/IQ estimator readout

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_dc_iq_est.blood` against verbatim libphy `dc_iq_est_high` and ROM
`dc_iq_est` disassembly: first pass APPROVE WITH NOTES (MEDIUM mock getter
mapping inconsistent; LOW samples=0xFFFFFFFF overflow/divide edge; LOW mock
default duplication style). Fixed get mapping/tests (get(4)=CFG1 disable
assert), added samples==0xFFFFFFFF None guard and test, documented ROM
wrap/div-by-zero and Blood guard. Delta APPROVE WITH NOTES (low note: doc ROM
div-by-zero behavior not re-read; guard correct either way). Registers,
signed shifts/division, clamp, linear+8/>>4, enable/disable order and timeout
None matched.

New file `phy_dc_iq_est.blood`:
- `DcIqEstimate { i, q, power }`.
- `c6_rom_dc_iq_est_high(samples, delay, max_polls) -> Option<DcIqEstimate>`:
  enable bounded; i=(reg0>>6)/(samples+1), q=(reg1>>6)/(samples+1),
  r2=reg2/(samples+1); p=max(0,r2*8-i*i-q*q); power=linear_to_db(p,0)+8;
  disable; None on enable timeout or samples=0xFFFFFFFF.
- `c6_rom_dc_iq_est(...)`: same with power=(linear_to_db(p,0)+8)>>4.
- `DcIqMock` and tests (i=8,q=6, high power 380, regular 23, disable clears
  bits; 94 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 94
passed, 0 failed.
