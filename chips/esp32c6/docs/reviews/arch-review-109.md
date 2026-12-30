# Architecture review 109: C6 write_pbus_mem

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_pbus_mem.blood` lines 1-145 against docs/reviews/c6-pbus-mem-evidence.txt
lines 1-222 (verbatim libphy write_pbus_mem + jump table relocations). Verdict
APPROVE; no findings; source cross-check complete. Verified 12-group table
mapping to 0x600A08E0..F4, per-group pack/masks, inner loop data/control writes
and cur increment, t6 recurrence s3=t4+t6, and test values 0x0C080700, data
0xAB, 132 writes. Reviewer ran validation: check ok, lint 0, 129 passed.

New file `phy_pbus_mem.blood`:
- Constants C6_PHY_PBUS_MEM_CTRL_REG=0x600A08C8,
  C6_PHY_PBUS_MEM_DATA_REG=0x600A08CC.
- `PbusMemInput` 12 array fields.
- `c6_rom_write_pbus_mem(inp)` with pbus_mem_group helper implementing the
  ROM's 12 groups.
- PbusMemMock and test.
- Evidence docs/reviews/c6-pbus-mem-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 129
passed, 0 failed.
