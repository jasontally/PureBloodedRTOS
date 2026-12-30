# Architecture review 108: C6 rx_pbus_reset and chip_v7_set_chan_ana

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rx_reset.blood` lines 1-98 against docs/reviews/c6-rx-reset-evidence.txt
lines 1-85 (verbatim libphy rx_pbus_reset and ROM chip_v7_set_chan_ana), plus
helper bodies c6_phy_pbus_force_test and c6_rfpll_set_channel. Verdict APPROVE
WITH NOTES; no defects. Low notes only: pow=1 already documented unused for
channels 1..14; channel.to_u16 safe for channels 1..14. Verified force_test
sequence 0/(flag?459:457)/(flag?395:393), final encoded words 0xE244/0xE2C4,
band from phy_param+0x4F, offset0, u16 store at 0x11C, Option return. Reviewer
ran validation: check ok, lint 0, 128 passed.

New file `phy_rx_reset.blood`:
- `c6_rom_rx_pbus_reset(flag,max_polls) -> bool`
- `c6_rom_chip_v7_set_chan_ana(channel,param_4f,delay,max_polls) -> Option<u16>`
- RxResetMock and tests.
- Evidence docs/reviews/c6-rx-reset-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 128
passed, 0 failed.
