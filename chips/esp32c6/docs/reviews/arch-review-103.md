# Architecture review 103: C6 wifi_set_tx_gain and 32-entry set_tx_gain_mem

Two fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`):

1. `phy_wifi_gain.blood` 1-225 against c6-wifi-gain-evidence.txt 240-302
   (verbatim wifi_set_tx_gain) and phy_bt_gain_init set_tx_gain_mem signature.
   Verdict APPROVE; no findings; complete source cross-check. Verified dco
   local pair construction, wifi_get_tx_tab call, pp_7 skip guard,
   set_tx_gain_mem(sel0,count32,tab_c=out3,tab_b=out2,tab_a=out1,dco,
   param_d0), ran flag and mock skip/run tests. Reviewer independently ran
   check ok, lint 0, 123 passed.

2. `phy_bt_gain_init.blood` 1-180 against c6-bt-gain-init-evidence.txt 1-156
   (set_tx_gain_mem disasm). Verdict APPROVE; no findings; complete source
   cross-check. Verified arrays generalized to 32 entries, loop bound count,
   wrapper pad16u/pad16i and count16, unchanged expected g0/g1/g2/ctrl.
   Reviewer independently ran check ok, lint 0, 123 passed.

Changes:
- `phy_bt_gain_init.blood`: c6_rom_set_tx_gain_mem tables [ru16;32]/[i8;32];
  pad16u/pad16i helpers; c6_rom_bt_set_tx_gain pads 16 -> 32 with count16;
  test arrays padded.
- `phy_wifi_gain.blood`: WifiSetTxGainResult, c6_rom_wifi_set_tx_gain,
  WifiSetGainMock and skip/run test.
- Evidence c6-wifi-gain-evidence.txt appended wifi_set_tx_gain disasm.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 123
passed, 0 failed.
