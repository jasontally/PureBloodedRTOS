# Architecture review 22: AGC register init PHY primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes addressed:
- stage4 unmasked a0<<4 matches libphy disassembly; documented small gain
  index precondition.
- RX_COMP0_REG aliased TOP+0x2C duplicated RX_GAIN_REG; removed duplicate
  constant and reused C6_PHY_RX_GAIN_REG.
- wrapper sequence still covered by reviewer hand-check; fake-MMIO test
  remains a suggestion.

Changes:
- `rf.blood`: AGC_CFG0/1/2/3/4 register constants and pure stage helpers +
  wrapper for agc_reg_init_new (CFG0/1/2/3/4 and RX_GAIN RMW sequence ending
  with 0x404 latch); literal stage tests.

Evidence:
- `blood-dev-new test --frozen`: 31/31 passed; check ok; lint 0 findings.
