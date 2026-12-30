# Architecture review 95: C6 gen_rx_gain_table_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rx_gain_table.blood` lines 1-110 against `docs/reviews/c6-rx-gain-gen-evidence.txt`
lines 1-174 (verbatim libphy gen_rx_gain_table_new + phy_rx_gain.o .rodata).
First pass APPROVE WITH NOTES with two MEDIUM bounds issues: (1) emit occurs
before stop check, so max_gain=41 emitted s1=42 and indexed T[7] (OOB); fixed
top guard max_gain<=40 and added in-loop s1>41 guard; (2) negative/high b_bytes
could make s1>41 and trap at T[s1/6]; fixed by in-loop guard returning count=0
with partial output, documented b<=41 contract, added b[0]=-1 test. Delta
APPROVE WITH NOTES; low doc fixed to distinguish top guard (zeroed out) vs
in-loop (partial out) and explain both guards. Verified T table [0,0x20,0x30,
0x38,0x3c,0x3e,0x3f], match/advance loop, emit formula, stop/full-loop counts,
test trace [0x7000..0x7003] count3, guard tests max_gain=41/len=9/b=-1.
Author validation: check ok, lint 0, 115 passed.

New file `phy_rx_gain_table.blood`:
- `C6_PHY_RX_GAIN_T_SMALL` 7 u16 table from rodata.
- `GenRxGainResult { out:[u32;85], count:u8 }`
- `c6_rom_gen_rx_gain_table_new(max_gain,gain_tab,a_bytes,b_bytes,len,debug)`
  pure table generator with guard contracts; debug prints omitted.
- Test trace and guard tests.
- Evidence `docs/reviews/c6-rx-gain-gen-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 115
passed, 0 failed.
