# Architecture review 90: C6 bt_txdc_cal_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_bt_txdc.blood` lines 1-119 against `docs/reviews/c6-bt-txdc-evidence.txt`
lines 1-91 (verbatim libphy bt_txdc_cal_new), plus helper bodies in
phy_bringup.blood, phy_pbus_init.blood, phy_txdc_cal.blood, and phy_pbus_rd.blood.
Verdict first pass: APPROVE WITH NOTES, no blocker/high/medium. Verified flags
bit12 skip, debug mode, xpd_tx_on(15,0), pbus_rd(1,1)+force_test(1,1),
force_test(4,2,param_14<<3), txdc_cal_new output, cleanup xpd_rx_on(0,param_2)
and work mode, flags|0x1000, and mock run/skip paths. Low findings addressed:
added failure-path test (pbus_status busy forces timeout -> None) with cleanup
assertions; delta caught MEDIUM that force_test bit assertion used mask 1
instead of bit1 (0x2), fixed to mask 2u32. Final assertions check work-mode
bit27 and force-test bit1 clear. Caller contract notes: param_14 and param_2
are explicit arguments (no global phy_param). Author validation: check ok,
lint 0, 110 passed.

New file `phy_bt_txdc.blood`:
- `BtTxdcCalResult { ran, flags, txdc:[u16;4] }`
- `c6_rom_bt_txdc_cal_new(flags,param_2,param_14,delay,max_polls) ->
  Option<BtTxdcCalResult>`: skip bit12; full calibration sequence; None on
  bounded failure after cleanup.
- BtTxdcMock with setter; run/skip/failure tests.
- Evidence `docs/reviews/c6-bt-txdc-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 110
passed, 0 failed.
