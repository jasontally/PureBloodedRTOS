# Architecture review 14: MAC TX channel offset PHY primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES, followed by follow-up review of the wrapper lines
(108-122) returning APPROVE with no findings. Low/style notes: if/else
followed by parenthesized expression is tested and correct; selector values
other than 0/2/3 not separately tested (code maps all else to 0).

Changes:
- `rf.blood`: C6_PHY_MAC_TX_CHAN_OFFSET_REG = 0x600A4400; pure
  phy_mac_tx_chan_offset_value(old, sel) sets low 2 bits (2/1/0 for sel
  2/3/other); single RMW wrapper c6_phy_mac_tx_chan_offset_new(sel); test.

Evidence:
- `blood-dev-new test --frozen`: 21/21 passed; check ok; lint 0 findings.
