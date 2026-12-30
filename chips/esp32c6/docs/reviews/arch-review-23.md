# Architecture review 23: baseband register init PHY primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes fixed:
deleted unused phy_bb_init_11a helper; parenthesized stage1b test expression;
documented that BB_INIT_9 shares phy_bb_init_8's clear-bit-25 mask.
Reviewer could not compare against disassembly; approval depends on author's
recovery (author self-checked and fixed one mask bug pre-review).

Changes:
- `rf.blood`: BB_INIT_0..12/MODEM register constants; pure stage helpers and
  wrapper for bb_reg_init_new implementing the full 97-instruction sequence,
  ending with inline BTBB cfg2 OR 0x000F000F plus call to
  c6_phy_btbb_wifi_bb_cfg2; literal stage tests.

Evidence:
- `blood-dev-new test --frozen`: 32/32 passed; check ok; lint 0 findings.
