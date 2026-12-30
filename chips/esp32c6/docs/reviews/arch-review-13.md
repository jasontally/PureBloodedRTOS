# Architecture review 13: additional pure-Blood PHY register primitives

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low note: phy_fft_scale
stage1 shifted a1 unmasked; fixed to `(a1 & 0xF) << 20` with test for a1=0x10.
Reviewer verified register addresses and mask arithmetic by hand.

Changes:
- `rf.blood`: added C6_PHY_CCA_CTRL_REG (0x600A4C5C) and
  C6_PHY_FFT_SCALE_REG (0x600A7800) with value helpers, tests and MMIO
  wrappers for phy_disable_cca_new (2 RMW passes) and phy_fft_scale_force
  (3 RMW passes) translated from libphy.a phy_reg.o.

Evidence:
- `blood-dev-new test --frozen`: 20/20 passed; check ok; lint 0 findings.
