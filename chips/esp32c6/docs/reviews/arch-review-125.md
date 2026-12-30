# Architecture review 125: C6 txdc_cal_pwdet_init

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_txdc_pwdet_init.blood` against docs/reviews/c6-txdc-pwdet-init-evidence.txt
(verbatim libphy txdc_cal_pwdet_init).

Review 1 CHANGES REQUESTED: MEDIUM restore 0x81C used full old81c instead of
zext low byte (evidence 0x180 zext.b s7); fixed to
`(r81c & 0xFFFFFF00) | (old81c & 0xFF)` and added second test old81c=0x12345678,
old810=0xFFFFFFFF expecting r81c=0x12345678, r810=0xFFFFFFF1. LOW doc:
header clarified Blood caller supplies initial dest values (vendor phy_param
copy), param_10 must be phy_param+0x10 halfword, and ROM
pbus_debugmode/pbus_workmode load a0=1/0 internally matching force_mode.
Re-review APPROVE WITH NOTES; no blocker/high/medium; low note header line20
says RMW 0x810 uses old value when code uses current read-back (evidence same
current read-back); wording only. Verified call order/args, both restores,
field pass offsets, cleanup, mock mapping, test arithmetic for r810/r81c;
[3,3,1,1] pass results rely on reviewed txdc_cal_pwdet + passing test run.

New file `phy_txdc_pwdet_init.blood`:
- `c6_rom_txdc_cal_pwdet_init(f18e_in,f190_in,f192_in,f194_in,param_10,
  skip_cleanup,delay_us,max_polls) -> Option<TxdcPwdetInitResult>`
- TxdcPwdetInitMock and zero-tone tests.
- Evidence docs/reviews/c6-txdc-pwdet-init-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 144
passed, 0 failed.
