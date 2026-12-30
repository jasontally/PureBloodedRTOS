# Architecture review 91: C6 bt_tx_pwctrl_init_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_bt_pwrctrl.blood` lines 1-206 against `docs/reviews/c6-bt-pwrctrl-evidence.txt`
lines 1-227 (verbatim libphy bt_tx_pwctrl_init_new), plus helper mappings in
phy_i2c.blood, phy_txcal_mode.blood, phy_bus helpers, and phy_pwrctrl_init.blood.
Verdict: APPROVE WITH NOTES; no blocker/high/medium findings. Verified flags
bit15 skip, I2C reads/writes of block 0x67 reg28..31, txcal_debug, force_test
sequence, pbus_rd(1,1), pbus_set_dco dco_a104, cal flag=true with explicit
+0xfb/+0xfe/+0xf8 buffers, writeback s3/s2, param_100=0, txcal_work_mode,
flags|0x8000. Low notes: param_100 returned as constant 0 and store order
before writeback not observable; param_2/param_12/txcal_debug/cal extra args
are explicit replacements for phy_param globals (caller contract, mappings
checked in their own owners); test covers skip/ran but not write ordering or
None path. Reviewer independently ran validation: check ok, lint 0, 111 passed.

New file `phy_bt_pwrctrl.blood`:
- `BtPwrctrlResult { ran, flags, reg28, reg30, cal:TxPwrctrlCalResult,
  param_100 }`
- `c6_rom_bt_tx_pwctrl_init_new(flags,param_2,param_3,param_12,param_13,
  param_14,param_2b,param_51,param_0e,param_10,param_18,txcap6,dco_a104,
  s1_in,out_in,workspace_in,ref_a,ref_b,delay,max_polls) -> Option<...>`
- BtPwrctrlMock and skip/ran tests.
- Evidence `docs/reviews/c6-bt-pwrctrl-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 111
passed, 0 failed.
