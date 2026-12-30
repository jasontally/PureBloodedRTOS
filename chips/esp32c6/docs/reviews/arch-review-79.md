# Architecture review 79: C6 rfcal_txiq_new orchestrator

Fresh Claude Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_rfcal_txiq.blood` and durable callee evidence
`docs/reviews/c6-rfcal-callee-evidence.txt` against verbatim libphy
`rfcal_txiq_new`, `ram_txcal_debuge_mode`, `ram_pbus_xpd_rx_on`,
`ram_pbus_force_mode`, and ROM `txcal_work_mode`/pbus wrappers: multiple
delta rounds. Initial findings: HIGH txcal_work_mode argument doc (resolved:
ROM wrapper takes no args; xpd_rx_on callee reads phy_param+2 and Blood wrapper
forwards param_2), MEDIUM TONE_CFG1 save timing (moved to before
get_power_atten), MEDIUM txcal_dco/dco_in split (callee ignores caller a1 and
reads phy_param+0x12/+0xA8; explicit args added), evidence gaps for
ram_txcal_debuge_mode/pbus_debugmode/pbus_workmode/xpd_rx_on/slot104
target/register constants (all supplied in committed evidence file, origin
commit df002cc confirmed via git show). Final delta APPROVE WITH NOTES, no
blocker/high/medium findings; notes: delay_us is microseconds by convention,
arch-review-50 revision not independently git-verified by reviewer, final
tests not re-run by reviewer.

New file `phy_rfcal_txiq.blood`:
- `c6_rom_rfcal_txiq_new(txcal_dco,dco_in,a3,a4,mode,param_12,ref_a,ref_b,
  param_2b,param_e,param_2,delay,max_polls) -> Option<u16>`:
  initial IQ swap set bit13/clear bit14; ram_txcal_debuge_mode; force_test
  (1,2,0); mode1 pbus_rd(1,1)->force_test(1,1,(rd|2)&FFFF)+pbus_set_dco;
  mode0 pbus_set_dco; mode2 loopback(true)+txdc_cal_new; save TONE_CFG1 after
  pre-steps; get_power_atten; txiq_cover_new; txcal_work_mode; clamp ±31/±63;
  pack ((c0&FF)<<7 &1F80)|(c1&7F); restore TONE_CFG1; mode2 loopback(false);
  set IQ bit14; None on bounded wait/timeout with cleanup.
- RfcalTxiqMock and mode0 test (Some(0), IQ 0x6000, TONE restored, writes>0;
  100 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 100
passed, 0 failed.
