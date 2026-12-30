# Architecture review 82: C6 txdc_cal_init_new

Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`) of `phy_txdc_init.blood`
against verbatim libphy `txdc_cal_init_new` disassembly plus callee evidence in
`docs/reviews/c6-rfcal-callee-evidence.txt`. First pass CHANGES REQUESTED
(HIGH: slot132 xpd_rx_on param_2 wiring justified only by callee; MEDIUM:
pbus_debugmode/workmode ROM argument values; LOW: doc skip semantics). Delta
APPROVE WITH NOTES after evidence: slot132 callee `ram_pbus_xpd_rx_on` reads
phy_param+2 (`lbu a2,2(a4)`); `pbus_debugmode`/`pbus_workmode` wrappers load
a0=1/0 before slot104 matching `c6_phy_pbus_force_mode` debug/work branches
(arch-review-50); bounded failure doc clarified to skip only measurement steps
while cleanup always runs. Low note: caller must supply same phy_param+2 byte.
Reviewer did not re-run final validation; author check ok, lint 0, 103 passed.

New file `phy_txdc_init.blood`:
- `c6_rom_txdc_cal_init_new(_param_10,param_2,out5,xpd_a0,xpd_a1,arg3,delay,
  max_polls) -> Option<[[u16;4];5]>`:
  pbus debug mode true; xpd_tx_on(xpd_a0,xpd_a1); if arg3!=0 pbus_rd(1,1) ->
  force_test(1,1,(rd|2)&0xFFFF); five iterations force_test(1,2,
  index_to_txbbgain(i)) + txdc_cal_new stored at out[i]; cleanup xpd_rx_on(0,
  param_2) + pbus work mode false; None on bounded failure.
- TxdcInitMock and tests for arg3=0 and arg3=1 paths (five results
  0x01FF/0x01FF/0x0100/0x0100, work-mode bit27 set).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 103
passed, 0 failed.

## Fresh full-file confirmation

A new fresh Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) with no
prior review context re-read `phy_txdc_init.blood` lines 1-147 (full file) and
`/tmp/c6_ref_txdci.txt` lines 1-166 plus callee evidence lines 135-430, and
re-ran validation (check ok, lint 0, 103 passed). Verdict: APPROVE WITH NOTES
(no blocker/high/medium). Low notes only: `.None` arm writes zeros to result
that is discarded; `index_to_txbbgain` runs after ok false (pure, harmless);
`c6_rom_txdc_cal_new` return-to-ROM-out mapping and mock expected values are
outside that file (covered by arch-review-78); header line count wording.
No code change required.
