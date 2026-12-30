# Architecture review 127: C6 phy_set_23dbm and register_chipv7_phy_init_param

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_register_leaves.blood` lines 1-92 against docs/reviews/c6-register-leaves-evidence.txt
lines 1-85 (verbatim libphy phy_set_23dbm + register_chipv7_phy_init_param).
Verdict APPROVE WITH NOTES; no blocker/high/medium. Low note: ran=false
returns zero explicit write fields (documented no-write representation).
Verified phy_set_23dbm param_4e=0 skip / nonzero writes 92 to buffer2/3 and
param+6; init_param copy ranges 0->50, 2..19->52..63, 24->66,
25..38->70..7D, 39..52->7E..8B, 53..66->8C..99, 67..75->67..6F, skipped
source bytes 1/20..23/76+; test endpoints match.

New file `phy_register_leaves.blood`:
- `c6_phy_set_23dbm(param_4e) -> Set23dbmResult`
- `c6_rom_register_chipv7_phy_init_param(src:[u8;76]) -> PhyInitParamCopies`
- Tests for both.
- Evidence docs/reviews/c6-register-leaves-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 146
passed, 0 failed.
