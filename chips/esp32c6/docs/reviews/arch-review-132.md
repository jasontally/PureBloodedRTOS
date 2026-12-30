# Architecture review 132: C6 frequency wait/disable leaves

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_freq_wait.blood` lines 1-153 against docs/reviews/c6-freq-wait-evidence.txt
lines 1-89 (verbatim phy_wait_freq_set_busy_new, phy_dis_hw_set_freq_new,
phy_dis_hw_set_freq_1). Verdict APPROVE WITH NOTES; no blocker/high/medium.
Low notes: (1) dis_hw_set_freq_1 calls phy_wait_freq_set_busy while Blood reuses
phy_wait_freq_set_busy_new; verified disassembly bodies at 0x296-0x2e4 and
0x32c-0x37a are identical instruction-for-instruction (only symbols differ),
so reuse is equivalent; (2) Blood returns None on wait timeout whereas ROM
ignores and still calls dis_hw_set_freq_reg, documented. Verified timestamp
0x600AD000 start read, bit8 check 0x600A00CC returning prior s0, diff>1000
condition, resetn timeout path, dis_hw_set_freq_new clear E7FFFFFF/OR10000000/
delay2/wait/delay20-on-true, test values 10000000/50000000/04000000 and mock
timestamp read count/step/timeout.

New file `phy_freq_wait.blood`:
- `c6_phy_wait_freq_set_busy_new(max_polls) -> Option<bool>`
- `c6_phy_dis_hw_set_freq_new(delay_us,max_polls) -> Option<bool>`
- `c6_phy_dis_hw_set_freq_1(delay_us,max_polls) -> Option<()>`
- FreqWaitMock and tests.
- Evidence docs/reviews/c6-freq-wait-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 151
passed, 0 failed.
