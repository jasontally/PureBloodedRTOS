# Architecture review 101: C6 rom_set_chan_cal_interp

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_chan_interp.blood` lines 1-36 against
`docs/reviews/c6-chan-interp-evidence.txt` lines 1-39 (verbatim ROM
rom_set_chan_cal_interp). Verdict APPROVE; no findings; source cross-check
complete. Verified unsigned a1=(channel-1)&0xFFFF, <=5 branch, 6..10 branch,
>10/0 fallthrough returning b2, signed trunc division, sign8 low-byte result,
and all test cases. Reviewer ran validation: check ok, lint 0, 121 passed.

New file `phy_chan_interp.blood`:
- `c6_rom_set_chan_cal_interp(cal:[i8;3], channel:u32) -> i8`
- Test cases endpoints/midpoints/fallthrough.
- Evidence `docs/reviews/c6-chan-interp-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 121
passed, 0 failed.
