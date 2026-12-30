# Architecture review 29: BT AGC gain max and LE delay getter primitives

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Note: lines 946-950 were
not shown because rf.blood ends at line 945 (confirmed by wc -l); test block
complete at line 945. All mask arithmetic and test literals checked by hand.

Changes:
- `rf.blood`: C6_BT_AGC_GAIN_MAX0/1 registers (0x600A2850/2840); pure helpers
  and wrapper for bt_agc_gain_max (two RMW passes); bt_bb_le_tx_on_delay_get
  and wrapper for bt_bb_get_le_tx_on_delay; literal tests.

Evidence:
- `blood-dev-new test --frozen`: 38/38 passed; check ok; lint 0 findings.
