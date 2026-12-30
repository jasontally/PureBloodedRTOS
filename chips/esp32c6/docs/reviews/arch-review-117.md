# Architecture review 117: C6 rxiq_cal_init

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rxiq_cal_init.blood` against docs/reviews/c6-rxiq-cal-init-evidence.txt
(verbatim libphy rxiq_cal_init, ROM pbus_debugmode/pbus_workmode, ROM
chip_v7_set_chan_ana, libphy ram_pbus_xpd_rx_on, and set_rx_gain_cal_iq_new
excerpts).

Review 1 CHANGES REQUESTED: medium pbus_debugmode arg source, pbus_workmode
mapping, +0xD4 store evidence, do_print mapping. Fixes/evidence: ROM
pbus_debugmode/workmode load a0=1/0 before slot104; callee excerpts show
set_rx_gain_cal_iq_new saves a2 pointer at 0x3c and stores result at
0x21e-0x220, reads phy_param+0x10 at 0x1c and +0xD0 at 0xa2.

Review 2 CHANGES REQUESTED: evidence missing for +0xD4, a1 wording, pbus_xpd
stale a1, extra params source. Regenerated evidence with actual disassembly
for ROM chip_v7_set_chan_ana (overwrites a1 with phy_param+0x4F), libphy
ram_pbus_xpd_rx_on (ignores incoming a1/a2; loads phy_param+2; uses incoming
a0), and set_rx_gain_cal_iq_new excerpts; docs updated.

Review 3 APPROVE WITH NOTES: no blocker/high/medium; low note header should
say flag dropped on None. Header lines 40-43 updated. Review 4 APPROVE WITH
NOTES: complete executable source cross-check, only low notes (documented
flag drop, dco_in on None arm harmless); callee bodies beyond excerpts
previously reviewed (arch-review-116 etc).

New file `phy_rxiq_cal_init.blood`:
- `c6_rom_rxiq_cal_init(a0_rd, a2_done, param_2, param_4f, param_10,
  param_d0, flag_a4, dco_in, txcap_buf, delay_us, max_polls) ->
  Option<RxiqCalInitResult>`
- RxiqCalInitMock and normal/cleanup-skip/flag-skip tests.
- Evidence docs/reviews/c6-rxiq-cal-init-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 137
passed, 0 failed.
