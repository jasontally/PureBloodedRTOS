# Architecture review 87: C6 tx_pwctrl_init_cal_new and tx_pwctrl_init_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_pwrctrl_init.blood` lines 1-253 against `docs/reviews/c6-pwrctrl-init-evidence.txt`
lines 1-458 (libphy tx_pwctrl_init_cal_new/tx_pwctrl_init_new, ROM
rom_set_txcap_reg, rom_chip_i2c_writeReg, rom_get_i2c_hostid, Blood wrappers).
First pass CHANGES REQUESTED with three MEDIUM findings on flag=true paths:
(1) post-loop upper window used constant 34 instead of s5=34/40; fixed to s5.
(2) flag=true called set_txcap_reg(selector 6) inside each loop iteration
instead of once before the loop; fixed: pre-loop selector 6 only when flag,
per-channel selector only when !flag, matching ROM order.
(3) pow=1 in c6_rfpll_set_channel lacked evidence; documented as unused because
channels 1/6/11 (deltas 0x0C/0x25/0x3E <= 0x54) take the switch path, matching
ROM call sites that only set a0/a1/a2. Next delta raised HIGH that
rom_set_txcap_reg used block 0x6B as command low byte instead of ROM a1=1;
refuted with ROM rom_chip_i2c_writeReg/rom_get_i2c_hostid disassembly: a1 is
never read, low byte is s1=original a0 (0x6B). A follow-up MEDIUM identified
missing CONF2 RMW side effect of rom_get_i2c_hostid in Blood write path; accepted
as documented known gap with ceiling (conf2 read-only input to master selection
here) and upgrade path (model RMW in phy_i2c.blood owner after hardware
verification) in both phy_rom_helpers.blood and phy_i2c.blood comments. Final
delta APPROVE WITH NOTES; low comment wording changed "every I2C access" to
"before each write". Author validation: check ok, lint 0, 108 passed.

New file `phy_pwrctrl_init.blood`:
- `TxPwrctrlCalResult { s1:[u8;3], out_s8:u8, workspace:[u8;3], param_18:i8 }`
- `c6_rom_tx_pwctrl_init_cal_new(flag,param_3,param_2b,param_51,param_0e,
  param_10,param_18,txcap6,s1_in,out_in,workspace_in,ref_a,ref_b,delay,
  max_polls) -> Option<TxPwrctrlCalResult>`: full channel [1,6,11] loop with
  flag-dependent constants, single pre-loop txcap write for bt flag,
  per-channel txcap for normal, rfcal deltas into s1/workspace/param_18,
  post-loop window adjustment (a0<=11 or a0>s5) with get_data_sat(...,40,-40)
  and byte-wrap subtracts; temporary phy_param+0x1A1 flag not represented.
- `TxPwrctrlInitResult` and `c6_rom_tx_pwctrl_init_new(...)`: bit20 skip path,
  txcal_debuge_mode, channel 1 switch, txcap selector 1, pwdet_ref_code(80),
  cal flag=false, txcal_work_mode, flags|0x100000, param_11c=11.
- PwrctrlInitMock and skip/ran tests (refs [100,100], param_11c 11).
- Evidence `docs/reviews/c6-pwrctrl-init-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 108
passed, 0 failed.
