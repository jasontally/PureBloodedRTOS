# Architecture review 113: C6 rxiq_cover_mg_mp_new

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rxiq_cover.blood` lines 1-141 against docs/reviews/c6-rxiq-cover-evidence.txt
lines 1-169 (verbatim libphy rxiq_cover_mg_mp_new + ROM rxiq_set_reg +
c6_rom_rxiq_set_reg wrapper) and phy_rxiq_mis.blood lines 28-61 signature.
First review APPROVE WITH NOTES: low finding that timeout comment implied no
observable state difference; fixed to say caller gets None and partial swap
writes stay in register. Duplicate swap constant was also removed to reuse
C6_PHY_IQ_SWAP_REG. Fresh re-review APPROVE WITH NOTES, no findings. Verified
two-iteration loop (s2 2 then 1), set_reg/mis calls, sign8 update, finish
clamps +/-31/+/-63 and writes, test vectors: output [31,-63], swap 0x105F0000,
6 writes; timeout [None], 2 writes, iq474 0xFFF70000.

New file `phy_rxiq_cover.blood`:
- `c6_rom_rxiq_cover_mg_mp_new(a0_init, delay_us, max_polls) -> Option<[i8;2]>`
- RxiqCoverMock and success/timeout tests.
- Evidence docs/reviews/c6-rxiq-cover-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 134
passed, 0 failed.
