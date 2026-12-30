# Architecture review 131: C6 frequency-control leaves

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_freq_leaves.blood` lines 1-96 against docs/reviews/c6-freq-leaves-evidence.txt
lines 1-39 (verbatim ROM freq_module_resetn + libphy phy_dis_hw_set_freq_reg +
phy_en_hw_set_freq_new).

Review 1 CHANGES REQUESTED: HIGH phy_dis_hw_set_freq_reg used 0x40000000 but
libphy `lui 0x4000` gives 0x04000000 (ROM freq_module_resetn uses `lui 0x40000`
=0x40000000); fixed code/doc/test to 0x0400_0000. Re-review APPROVE, no
findings. Verified resetn masks BFFFFFFF then OR40000000 (2 writes from all
ones final FFFFFFFF); dis_hw_set_freq_reg OR04000000 + delay2 (all ones stays
all ones write1; from0 ->04000000); en_hw_set_freq_new &E7FFFFFF ->E7FFFFFF.

New file `phy_freq_leaves.blood`:
- `c6_rom_freq_module_resetn()`
- `c6_phy_dis_hw_set_freq_reg(delay_us)`
- `c6_phy_en_hw_set_freq_new()`
- FreqLeafMock and tests.
- Evidence docs/reviews/c6-freq-leaves-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 150
passed, 0 failed.
