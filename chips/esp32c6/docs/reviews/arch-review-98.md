# Architecture review 98: C6 bt_gain_offset

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_bt_gain_offset.blood` lines 1-77 against
`docs/reviews/c6-bt-gain-offset-evidence.txt` lines 1-40 (verbatim ROM
bt_gain_offset). Verdict APPROVE (delta read lines 67-77 to cover test tail);
no findings. Verified register addresses 0x600A2848/0x600A2868, masks
0x00FFFFFF/0xFF00FFFF, shifts/masks 24 and 16 for both regs, expected values
0x50505678 / 0x5050DEF0, and 4 writes. Low note: write-count assertion was
present at line 76 (outside first 1-75 read) and stray `?` comment removed;
delta confirmed both. Reviewer ran validation in first pass: check ok, lint 0,
118 passed; author reran after comment edit: same.

New file `phy_bt_gain_offset.blood`:
- Constants C6_PHY_BT_GAIN_OFFSET0_REG=0x600A2848,
  C6_PHY_BT_GAIN_OFFSET1_REG=0x600A2868.
- `c6_rom_bt_gain_offset(a0)`: two RMW steps per register (hi bits24..31, mid
  bits16..23).
- BtOffsetMock and test.
- Evidence `docs/reviews/c6-bt-gain-offset-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 118
passed, 0 failed.
