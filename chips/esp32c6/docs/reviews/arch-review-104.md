# Architecture review 104: C6 phy_set_most_tpw and chan14_mic_cfg

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_most_tpw.blood` lines 1-110 against `docs/reviews/c6-most-tpw-evidence.txt`
lines 1-63 (verbatim libphy phy_set_most_tpw and chan14_mic_cfg), plus
c6_rom_wifi_set_tx_gain signature. Verdict APPROVE WITH NOTES; no
blocker/high/medium findings. Low doc note: clarify caller persists pp6_new
(no global store) - fixed. Reviewer verified phy_set_most_tpw tail call
(pp6_new, channel, debug false), chan14 register masks 0xFFFF9FFF|0x2000 and
|0x6000, pp_24 low byte/pp_6 selection, tail call, mock mic values 0x2000/0x6000
and ran=false with pp_7=1. Table values -10/23 verified in arch-review-102.
Reviewer ran validation: check ok, lint 0, 124 passed; author reran after doc
edit: same.

New file `phy_most_tpw.blood`:
- Constant C6_PHY_MIC_CFG_REG=0x600A7400.
- `c6_rom_phy_set_most_tpw(pp6_new,channel,cal,param_f7,param_123,param_8,
  pp_7,phy_18e,phy_190,phy_192,phy_194,param_d0,delay) -> WifiSetTxGainResult`
- `c6_rom_chan14_mic_cfg(is_chan14,pp_24,pp_6,...) -> WifiSetTxGainResult`
- MostTpwMock and test for both branches.
- Evidence `docs/reviews/c6-most-tpw-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 124
passed, 0 failed.
