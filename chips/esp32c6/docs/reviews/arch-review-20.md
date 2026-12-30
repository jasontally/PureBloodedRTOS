# Architecture review 20: TX PAON PHY primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low note: add
zero-input mask assertions (added for all five stage helpers). Base constant
C6_PHY_BB_BASE=0x600A0000 was verified in prior reviews (rf.blood:8).

Changes:
- `rf.blood`: C6_PHY_TX_PAON0/1/2/3/4_REG registers; pure stage helpers and
  wrapper for tx_paon_set_new (PAON0 RMW, PAON3 RMW, PAON1 write 0x140CF81E,
  PAON2 RMW, PAON4 stage5+reread stage6); literal and zero-input tests.

Evidence:
- `blood-dev-new test --frozen`: 29/29 passed; check ok; lint 0 findings.
