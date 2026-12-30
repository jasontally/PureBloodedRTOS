# Architecture review 28: BT LE TX on-delay and RX info primitives

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Notes: u32 shift wrap and
wrapping_sub behavior correct for all inputs; literal expectations confirmed
by hand; reviewer did not inspect bt_bb_v2.o disassembly.

Changes:
- `rf.blood`: C6_BT_BB_LE_TX_ON_DELAY_REG (0x600A2010) and
  C6_BT_BB_CUR_RX_INFO_REG (0x600A20B0); pure helper/wrapper for
  bt_bb_set_le_tx_on_delay; raw-read wrapper for bt_bb_get_cur_rx_info;
  literal tests.

Evidence:
- `blood-dev-new test --frozen`: 37/37 passed; check ok; lint 0 findings.
