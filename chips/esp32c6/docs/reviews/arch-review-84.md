# Architecture review 84: C6 tx_cap_init_loop, pbus xpd_tx_off, set_loopback_gain

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_txcap_init.blood` (1-196), new functions/tests in `phy_pbus_init.blood`
(55-110, 180-196), and durable evidence `docs/reviews/c6-txcap-init-evidence.txt`
(1-364). First pass CHANGES REQUESTED: HIGH that rfcal_txcap_loop call passed
0,0 instead of ROM debug/out pointer; earlier wrapper had bogus ref_a/ref_b
placeholders. Fixed by changing `c6_rom_rfcal_txcap_loop` signature to
`(_debug: bool, delay_us, max_polls) -> Option<[u8;2]>` (a0 debug gates
omitted prints, return replaces a1 out pointer), adding ceiling comment that
phy_printf binding would restore prints, computing debug=(param_10>>7)&1 and
forwarding it; updated caller/test. Delta APPROVE WITH NOTES; no
blocker/high/medium. Verified channels [1,6,11], band param_51, bit14/15
set+clear order, loopback gain, pbus_rx_dco_cal args/shared dco, I2C block 0x6B
reg2 writes, tone step 60 +/-24 with max 2 attempts and 32..46 stop, per-channel
cleanup order, xpd_tx_off five writes, set_loopback_gain seven writes, pbus
debug/work slot104 and xpd_rx_on param_2 callee, and last I2C 0x05000067.
Some helper bodies/slot104 body outside read ranges but previously reviewed in
arch-review-50/79/83. Author validation: check ok, lint 0, 105 passed.

Files:
- `phy_txcap_init.blood`: `TxCapInitResult { caps:[[u8;2];3], dco:[i16;2] }` and
  `c6_rom_tx_cap_init_loop(param_10,param_2,param_51,dco_in,delay,max_polls)`;
  TxCapInitMock and three-channel test (caps [7,13] x3, dco [1,1], work-mode
  bit27, cleanup I2C command).
- `phy_pbus_init.blood`: `c6_rom_pbus_xpd_tx_off(max_polls)`,
  `c6_rom_set_loopback_gain(a0,a2,max_polls)`, tests (0x8000 and 0x10804 final
  force_test encodings).
- `phy_txcap_loop.blood`: parameter cleanup from review.
- `docs/reviews/c6-txcap-init-evidence.txt`: libphy tx_cap_init_loop, rodata
  channel bytes, ROM tx_off/set_loopback_gain disassembly.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 105
passed, 0 failed.
