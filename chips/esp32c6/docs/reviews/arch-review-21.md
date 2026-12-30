# Architecture review 21: RX compensation and BTBB/Wi-Fi cfg2 primitives

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE, no findings. Register bases confirmed by grep; mask arithmetic and
tests checked by hand.

Changes:
- `rf.blood`: C6_PHY_RX_COMP0_REG (TOP+0x2C), C6_PHY_RX_COMP1_REG (TOP+0xA0),
  C6_PHY_BTBB_WIFI_CFG2_REG (BB+0x7CD0); pure helpers and wrappers for
  set_rx_comp_new (two RMW passes) and btbb_wifi_bb_cfg2 (OR 0x000F000B,
  single RMW); literal tests.

Evidence:
- `blood-dev-new test --frozen`: 30/30 passed; check ok; lint 0 findings.
