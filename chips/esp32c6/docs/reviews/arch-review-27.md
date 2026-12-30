# Architecture review 27: BT baseband correlation threshold primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE, no findings. Mask field widths, stage5 shift truncation, wrapper
reread order, and all 11 literal assertions checked by hand.

Changes:
- `rf.blood`: CORR_CFG0/1/2 register constants; bt_bb_corr_stage1..5 pure
  helpers and c6_bt_bb_set_corr_thresh_le wrapper translated from libbtbb.a
  bt_bb_v2.o; literal tests.

Evidence:
- `blood-dev-new test --frozen`: 36/36 passed; check ok; lint 0 findings.
