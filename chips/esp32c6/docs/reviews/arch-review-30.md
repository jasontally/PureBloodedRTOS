# Architecture review 30: BT AGC target set primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: added all-ones
assertions for low/s5-s9 helpers. Reviewer verified 13-pass wrapper order
(TARGET0/1/2/GAIN_MAX1/TARGET0/1/GAIN_MAX1/TARGET3/TARGET4) and masks by hand.

Changes:
- `rf.blood`: TARGET0..4 register constants; bt_agc_target_low/s3..s9 pure
  helpers and c6_bt_agc_target_set wrapper translated from libbtbb.a
  bt_bb_v2.o; literal and all-ones tests.

Evidence:
- `blood-dev-new test --frozen`: 39/39 passed; check ok; lint 0 findings.
