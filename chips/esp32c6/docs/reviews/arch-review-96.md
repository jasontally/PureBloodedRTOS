# Architecture review 96: C6 rfrx_gain_index_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rx_index.blood` lines 1-41 against `docs/reviews/c6-rx-index-evidence.txt`
lines 1-81 (verbatim libphy rfrx_gain_index_new + phy_rx_cal.o .rodata).
Verdict: APPROVE, no blocker/high/medium/low findings; source cross-check
complete. Verified table0 [0x40,0x41,0x43,0x6b,0x77,0x79,0x7b,0x7f] and
table1 [0x41,0x43,0x6b,0x77,0x79,0x7b,0x7f], mode==0 scans 8 entries else 7,
lhu u16 compared with u32 gain, return index or count, all test assertions.
Reviewer ran validation: check ok, lint 0, 116 passed.

New file `phy_rx_index.blood`:
- `C6_PHY_RFRX_INDEX_TAB0` [u16;8], `C6_PHY_RFRX_INDEX_TAB1` [u16;7]
- `c6_rom_rfrx_gain_index_new(mode,gain) -> u32`
- Test table lookups.
- Evidence `docs/reviews/c6-rx-index-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 116
passed, 0 failed.
