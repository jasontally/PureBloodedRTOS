# Architecture review 111: C6 get_iq_value and set_lb_txiq_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_lb_txiq.blood` lines 1-88 against docs/reviews/c6-lb-txiq-evidence.txt
lines 1-72 (verbatim libphy get_iq_value and set_lb_txiq_new) and existing
c6_rom_txiq_set_reg body. Verdict APPROVE; no findings; source cross-check
complete for scope (phy_get_data_sat body outside scope; prior reviewed). Verified
get_iq_value sign8/shift masks, set_lb call order, mock values IQ [0,-60],
txiq_set_reg 100,true -> 31/0xFFFFFFDF, set_lb final 0xFFFFF040 writes=2.
Author validation: check ok, lint 0, 131 passed.

New file `phy_lb_txiq.blood`:
- `c6_rom_get_iq_value(value) -> [i8;2]`
- `c6_rom_set_lb_txiq_new(value) -> [i8;2]` using reviewed c6_rom_txiq_set_reg.
- LbTxiqMock and tests.
- Evidence docs/reviews/c6-lb-txiq-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 131
passed, 0 failed.
