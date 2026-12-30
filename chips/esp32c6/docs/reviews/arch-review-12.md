# Architecture review 12: first pure-Blood RF register primitives

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes fixed:
bt-filter test now asserts literal 0xFE3FFFFF; rfrx test covers off stage1;
constant prefix unified to C6_PHY_*. Reviewer did static read only, not a
libphy.a disassembly comparison; hardware wrappers untested as expected.

Changes:
- New `PureBloodedESP32C6/rf.blood`: PHY MMIO windows/registers and pure
  bit-manipulation + MMIO wrappers translated from libphy.a (phy_reg.o):
  force_txrx_off, bt_filter_reg_new, noise_floor_auto_set_new, rfrx_sat_rst.
  No vendor blob linked/called.

Evidence:
- `blood-dev-new test --frozen`: 18/18 passed; check ok; lint 0 findings.
