# Architecture review 102: C6 wifi_get_tx_tab/gain and general TX gain helper

Two fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`):

1. `phy_wifi_gain.blood` 1-103 against `docs/reviews/c6-wifi-gain-evidence.txt`
   1-240 (libphy wifi_get_tx_gain_new, wifi_get_tx_tab, phy_tx_gain.o .rodata),
   plus phy_chan_interp.blood and generalized helper signature. First pass
   APPROVE WITH NOTES, no high/medium. Verified tables TAB1/TAB2/TAB3, interp
   and bias, 32-iteration loop, out1/out2/out3 mapping, wrapper target/offset,
   and test vector out1=-10,out2=0,out3=23. Low notes addressed: wrapper comment
   now says cal/pp_6 caller-supplied; s1 low-byte comment corrected after delta
   (bias=-interp, s1=(interp&0xFF) only for out1 low byte).

2. `phy_bt_gain.blood` refactor: c6_rom_get_tx_gain_value_new generalized to
   [i16;16] tables with explicit count (1..16 documented) and limit; BT wrapper
   pads 14-entry tables via pad16 and passes count14 limit12; test updated.
   Delta review checked signature head lines 101-124 and count contract doc;
   APPROVE WITH NOTES, no high/medium. Low note: count bound documented not
   enforced (callers pass 14/16).

Author validation: `blood check .` ok; `blood lint .` 0 findings; `blood test .`
122 passed, 0 failed.

Changes:
- `phy_wifi_gain.blood`: C6_PHY_WIFI_TX_TAB1/2/3, WifiTxGainTabs,
  `c6_rom_wifi_get_tx_gain_new`, `c6_rom_wifi_get_tx_tab`, test.
- `phy_bt_gain.blood`: generalized `c6_rom_get_tx_gain_value_new`, pad16 helper,
  updated BT call/test.
- Evidence `docs/reviews/c6-wifi-gain-evidence.txt`.
