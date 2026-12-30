# Architecture review 94: C6 bt_tx_gain_init orchestrator

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_bt_gain_wrap.blood` lines 1-168 against `docs/reviews/c6-bt-gain-wrap-evidence.txt`
lines 1-293 (libphy bt_tx_gain_init, ROM chan_to_freq/set_channel_rfpll_freq,
libphy ram_set_chan_freq_sw_start/freq_chan_en_sw, libphy phy_get_romfunc_addr,
ROM phy_get_romfuncs). First pass APPROVE WITH NOTES with MEDIUM that
c6_phy_freq_set_chan_sw_start dropped a1/a2 arguments; resolved by callee
disassembly showing ram_set_chan_freq_sw_start only forwards a0 and ignores
a1/a2; docs updated in phy_freq.blood and phy_rfpll.blood. Delta APPROVE WITH
NOTES; residual note asked to link g_phyFuns+20 identity: ROM phy_get_romfuncs
returns rom_phyFuns at 0x4087fa04 and phy_get_romfunc_addr stores
ram_set_chan_freq_sw_start at 20(a0); appended as final evidence lines 277-293.
Test comment reworded. No blocker/high/medium open. Reviewer verified sequence:
0x985/2437 switch path, set_txcap selector6, txdc flags/dco entry0 threading,
pwctrl with updated dco_a104[0], fc/fe from cal or originals on skip,
bt_set_tx_gain(debug=false, dco table), None on bounded failure; mock skip-both
test flags 0x9000 gives tables tab_c0=2/tab_b0=0/tab_a0=8, txcap I2C command
0x0500026B, writes>0. Author validation: check ok, lint 0, 114 passed.

New file `phy_bt_gain_wrap.blood`:
- `BtTxGainInitResult { flags, txdc, pwctrl, tables }`
- `c6_rom_bt_tx_gain_init(...) -> Option<BtTxGainInitResult>`
- BtGainWrapMock and skip-both test.
- Evidence `docs/reviews/c6-bt-gain-wrap-evidence.txt` (also appended switch
  callee evidence).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 114
passed, 0 failed.
