# Architecture review 93: C6 BT TX gain wrappers

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_bt_gain_init.blood` lines 1-169 against `docs/reviews/c6-bt-gain-init-evidence.txt`
lines 1-300 (libphy set_tx_gain_mem, bt_get_tx_tab, bt_set_tx_gain,
write_gain_mem_new), plus helpers in phy_bt_gain.blood, rf.blood,
phy_cal_leaves.blood, phy_leaves.blood, phy_txiq_init.blood. First pass
CHANGES REQUESTED: HIGH that a1 packing used 0x00010000 instead of ROM
`lui s10,0x10000` = 0x10000000; test encoded wrong 0x80151111. Fixed constant
to 0x10000000 and expectation to 0x90151111; low doc note added param_d0 is
u16 from phy_param+0xd0. Delta APPROVE with no open findings. Reviewer re-derived
g1 0x90151111, checked g0 0xCCC89234, g2 0x83, ctrl 0xABC92800, set_tx_gain_mem
packing, bt_get_tx_tab/bt_set_tx_gain wiring, helper mappings; tables/step
scaling archived in docs/reviews/c6-bt-gain-evidence.txt and arch-review-92.
Author validation: check ok, lint 0, 113 passed.

New file `phy_bt_gain_init.blood`:
- `c6_rom_bt_get_tx_tab(param_fc,param_fe,param_8,param_124,debug) ->
  BtTxGainTables`
- `c6_rom_set_tx_gain_mem(sel,count,tab_c,tab_b,tab_a,dco_a104,param_d0,delay)`
- `c6_rom_bt_set_tx_gain(debug,param_fc,param_fe,param_8,param124,dco_a104,
  param_d0,delay) -> BtTxGainTables`
- BtGainInitMock and table/packing test.
- Evidence `docs/reviews/c6-bt-gain-init-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 113
passed, 0 failed.
