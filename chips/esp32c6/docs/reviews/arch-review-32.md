# Architecture review 32: BT AGC detect set primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Info note: final DET5
write was inline/untested; extracted named helper bt_agc_detect_s13 with test.
Reviewer verified all mask/field widths and wrapper order/mapping by hand.

Changes:
- `rf.blood`: DET0..5 register constants; bt_agc_detect_s1..s14 pure helpers
  and c6_bt_agc_detect_set 14-pass wrapper translated from libbtbb.a
  bt_bb_v2.o; literal tests.

Evidence:
- `blood-dev-new test --frozen`: 41/41 passed; check ok; lint 0 findings.
