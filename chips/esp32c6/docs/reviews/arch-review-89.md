# Architecture review 89: C6 save_pbus_reg

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
the `c6_phy_save_pbus_reg` addition in `phy_pbus_init.blood` (function lines
100-125, mock read32 lines 140-165, test line 211) against
`docs/reviews/c6-save-pbus-evidence.txt` (verbatim libphy save_pbus_reg).
Verdict: APPROVE; no blocker, high, medium, or low findings. Verified six
reads at 0x600A08E0..0x600A08F4 into [u32;6] corresponding to ROM stores at
phy_param+0x30..0x44, mock returns 100..105, test compares full array, no
duplicate definition. Reviewer independently ran validation: check ok, lint 0,
109 passed.

Change:
- `phy_pbus_init.blood`: added `c6_phy_save_pbus_reg() -> [u32;6]`; extended
  PbusInitMockMmio read32 for 0x600A08E0..F4; added array assertion.
- Concluded write_gain_mem_new was already ported in rf.blood; no new gain
  file added (removed scratch draft).
- Evidence `docs/reviews/c6-save-pbus-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 109
passed, 0 failed.
