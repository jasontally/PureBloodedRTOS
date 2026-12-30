# Architecture review 37: pure-Blood BT baseband v2 init and LP reload fix

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. Manual wrappers (`rf.blood` 1128-1330, tests 1748-1770): APPROVE WITH NOTES.
   Medium findings: vendored u32 wraparound arithmetic in
   c6_bt_bb_tx_cca_period_s0/s1 and c6_bt_bb_set_zb_tx_on_delay_s0 would trap
   in Blood. Fixed by marking those helpers `@overflow(wrap)`. Low notes:
   normalized mask literal; duplicate rx_set s3/s10 accepted.
2. Generated RMW wrappers (`rf.blood` 1330-1747): APPROVE WITH NOTES. No
   structural errors; every OR constant lies inside its cleared mask and
   wrapper read/write addresses match. Notes on intentional masks.
3. Delta re-review (`rf.blood` 1258-1288, 1330-1380, `lp_core.blood` 15-38):
   APPROVE WITH NOTES. `@overflow(wrap)` helpers correct; dpo_set s16-s19 and
   wrapper structurally consistent (s0-s15 covered in review 1 range); LP
   LPBUS bit31 mux select + bit30 update matches ESP-IDF lp_aon_struct.h.
   No blocker/high/medium findings after fixes.

Changes:
- `rf.blood`: translated BT baseband v2 init sequence from libbtbb.a:
  parameterized wrappers for tx_set, set_rx_comp, agc_gain_set, bb_rx_set,
  bb_v2_rx_set, tx_cca_period, set_zb_tx_on_delay, top-level
  `c6_bt_bb_v2_init`; generated pure stage helpers/wrappers for
  bt_bb_rx_dpo_set, bt_bb_rx_correlator_set, zb_rx_core_set,
  zb_rx_v0_0_set, zb_rx_auto_sel, bt_agc_restart_set, bt_agc_recorrect_set,
  bt_agc_v2_set, set_gauss_coeff_1m/2m, ieee802154_txon_delay_set; literal
  mask tests.
- `lp_core.blood`: `lp_core_load_words` selects HP fast LP-SRAM access
  (LPBUS bit31) with update bit30 before HP writes, so a later reload after an
  HP reset can rewrite LP memory after a prior lp_core_start left the mux on
  the LP side.

Evidence:
- `blood-dev-new test --frozen`: 46/46 passed; check ok; lint 0 findings.
- Hardware probe of `c6_bt_bb_v2_init` on C6: executes without panic, but
  PHY/BB reads remain unchanged (0 writes masked) until the modem power/clock
  enable sequence (pure-Blood esp_phy_enable counterpart) is implemented; the
  ceiling is documented in rf.blood and printed registers matched debug output.
