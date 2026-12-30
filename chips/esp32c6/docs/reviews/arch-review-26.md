# Architecture review 26: BT baseband RX filter primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low note: stage helper
silently treated unknown stages as stage 5; added assert stage in 1..5.
Reviewer verified mask arithmetic and tests by hand.

Changes:
- `rf.blood`: C6_BT_BB_RX_FILTER_REG=0x600A20FC; bt_bb_rx_filter_stage and
  wrapper for bt_bb_rx_filter_sel (five RMW passes); literal tests.

Evidence:
- `blood-dev-new test --frozen`: 35/35 passed; check ok; lint 0 findings.
