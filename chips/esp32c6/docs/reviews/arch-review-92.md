# Architecture review 92: C6 BT TX gain table math

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_bt_gain.blood` lines 1-153 against `docs/reviews/c6-bt-gain-evidence.txt`
lines 1-376 (libphy get_tx_gain_value_new, bt_get_tx_gain_new, bt_get_tx_tab,
bt_set_tx_gain, phy_tx_gain.o .rodata). First pass CHANGES REQUESTED: HIGH that
TAB1 indices 4/5 were 21,19 instead of rodata 15,13. Fixed to 15,13 and added
explicit assertions TAB1[4]==15, TAB1[5]==13. Appended bt_get_tx_tab and
bt_set_tx_gain disassembly confirming zero table2 (memset sp+72,28), table1
rodata+0x44, table3 rodata+0x60, caller output array mappings (tab_a a6/byte,
tab_b a7/u16, tab_c stack arg8/u16), start_level -96, step byte 3 scaled <<2 to
12, and s7=offset-target. Delta APPROVE WITH NOTES: no blocker/high/medium;
low comment fixed to state stack step 3 scaled to 12. Assumption noted:
.LANCHOR1 is .rodata base; offsets +0x44..+0x7c exactly cover the 0x7c .rodata
section. Author validation: check ok, lint 0, 112 passed.

New file `phy_bt_gain.blood`:
- `C6_PHY_BT_TX_TAB1` [63,47,31,23,15,13,7,5,3,2,1,0,0,0], `C6_PHY_BT_TX_TAB3`
  [27,20,9,0,-12,-22,-35,-45,-56,-68,-81,-105,-105,-105].
- `TxGainValueResult` and `c6_rom_get_tx_gain_value_new(index,value,table1,
  table2,table3,bias)` with 14-entry signed search and post bias decrement.
- `BtTxGainTables` and `c6_rom_bt_get_tx_gain_new(cal_b1,target,offset,
  table1,table2,table3,start_level,step,debug)` 16-iteration clamp/lookup/
  delta-byte loop.
- Test verifies -60 selects index 9, out_step 8, tab_c[0]=2, tab_b[0]=0,
  tab_a[0]=8, plus TAB1[4]/[5].
- Evidence `docs/reviews/c6-bt-gain-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 112
passed, 0 failed.
