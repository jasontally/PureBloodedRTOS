# Architecture review 110: C6 set_pbus_mem

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_pbus_set.blood` lines 1-91 against docs/reviews/c6-pbus-set-evidence.txt
lines 1-187 (verbatim libphy set_pbus_mem + phy_pbus.o .rodata). Verdict
APPROVE WITH NOTES; no findings in file. Verified all 12 arrays:
a0 dyn0/constants, a1 ro+8, a2 ro+28, a3 ro+60, a4 ro+80, a5=[5401FF],
a6=a0 idx2=1717FF, a7=a1, a8=a2 idx1=14FDFF idx2=(p14<<12)|4801FF, a9=a3,
a10=[14FDFF,5781FF,F30000], a11=[5401FF], call order write_pbus_mem then
save_pbus_reg. Mock values/write count rely on helpers reviewed in
arch-review-109/89 (not re-read in this chunk). Reviewer ran validation: check
ok, lint 0, 130 passed.

New file `phy_pbus_set.blood`:
- `c6_rom_set_pbus_mem(param_2,param_14) -> [u32;6]`
- SetPbusMock and test (saved[0]=0x0C080700, saved[1]=0x1915140D,
  saved[5]=0x3B3B3A38, last data 0x5401FF, 132 writes).
- Evidence docs/reviews/c6-pbus-set-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 130
passed, 0 failed.
