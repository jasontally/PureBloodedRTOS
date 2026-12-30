# Architecture review 33: BT AGC RSSI threshold primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Notes: file ends at
line 1130 (confirmed by wc -l); DET0/DET3/DET4 constants defined at lines
88-93 and verified in prior reviews; wrapper sequence verified by reading.
Mask/field arithmetic and literal tests checked by hand.

Changes:
- `rf.blood`: bt_agc_rssi_thresh_s1/s2/s3 pure helpers and
  c6_bt_agc_rssi_thresh three-pass wrapper translated from libbtbb.a
  bt_bb_v2.o; zero/all-ones tests.

Evidence:
- `blood-dev-new test --frozen`: 42/42 passed; check ok; lint 0 findings.
