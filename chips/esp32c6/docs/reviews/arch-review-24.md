# Architecture review 24: PHY reg_set_new primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
First pass APPROVE WITH NOTES; medium was scope-only (TX_PAON3/base
constants outside read range); low doc comment said six passes, body has five.
Fixed comment to five; follow-up review read lines 1-45 and 418-435,
confirmed PAON3=0x600A08F8 and base constants, final verdict APPROVE with no
open findings.

Changes:
- `rf.blood`: REG_SET_0..3 constants; pure mask helpers and wrapper for
  reg_set_new from phy_init.o (PAON3 low byte=4, SET0 OR 0x80000000, SET1
  clear bit29, SET2 OR 0x80008000, SET3 field 0x1500); literal tests.

Evidence:
- `blood-dev-new test --frozen`: 33/33 passed; check ok; lint 0 findings.
