# Architecture review 100: C6 phy_11p_set

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_11p.blood` lines 1-127 against `docs/reviews/c6-11p-evidence.txt`
lines 1-219 (verbatim libphy phy_11p_set), plus phy_i2c write helper body and
command packing. Verdict APPROVE WITH NOTES; no high/medium findings. Low note:
Blood saturates quotient-8 to 0 while ROM wraps (unreachable because pp_e8 u8
makes quotient >=57) - noted no change needed. Reviewer independently verified
entry stores, a3/a2 selection, CLK_CONF1/AGC30 masks, s0 calculation/clamp,
both 8-write register/value sequences, command packing, and test expected
values (clk FFFFFFF7/FFFFFFE3, last cmd 053F0F67/05220F67, 8 writes).
Unchecked by reviewer: slot g_phyFuns+88 target identity (ROM table 0x58 =
rom_i2c_writeReg previously established in evidence c6-bt-gain-wrap). Reviewer
ran validation: check ok, lint 0, 120 passed.

New file `phy_11p.blood`:
- Constants C6_PHY_11P_CLK_CONF1_REG=0x600A981C, C6_PHY_11P_AGC30_REG=0x600A7030.
- `c6_phy_11p_set(pp_28,pp_29,pp_e8,pp_e9,pp_ea,max_polls) -> bool`: both
  enabled and disabled paths with bounded I2C writes block 0x67 regs 4..15.
- Phy11pMock and tests for both paths.
- Evidence `docs/reviews/c6-11p-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 120
passed, 0 failed.
