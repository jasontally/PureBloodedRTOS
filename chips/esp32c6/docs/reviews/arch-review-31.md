# Architecture review 31: BT AGC gain offset primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: documented
unmasked a0 shift precondition (8-bit gain offset, matches vendor); wrapper
sequence verified by reading (no fake-MMIO test, acceptable).

Changes:
- `rf.blood`: C6_BT_AGC_OFFSET0/1 register constants; bt_agc_offset_s1/s2
  pure helpers and c6_bt_agc_gain_offset four-pass wrapper translated from
  libbtbb.a bt_bb_v2.o; literal tests.

Evidence:
- `blood-dev-new test --frozen`: 40/40 passed; check ok; lint 0 findings.
