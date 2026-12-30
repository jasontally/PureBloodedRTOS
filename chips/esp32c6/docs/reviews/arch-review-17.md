# Architecture review 17: CCA enable and gain memory PHY primitives

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low note: helper treats
any stage != 1 as stage 2; only call sites pass 1/2 (left as is).

Changes:
- `rf.blood`: C6_PHY_GAIN_MEM0/1/2_REG (0x600A08CC/8D0/8D4) and
  C6_PHY_GAIN_CTRL_REG (0x600A08C8); phy_enable_cca_value/helper and wrapper
  for phy_enable_cca_new (two RMW clears); phy_write_gain_ctrl_value/helper
  and wrapper for write_gain_mem_new (three data writes + control RMW);
  literal/pattern tests.

Evidence:
- `blood-dev-new test --frozen`: 26/26 passed; check ok; lint 0 findings.
- Hardware read-back probe validated recovered PHY register window
  (bt=38339588 sat=4118284288 cca=0) through pure-Blood MMIO.
