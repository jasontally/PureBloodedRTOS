# Architecture review 74: C6 TX tone linear power and mismatch power

Fresh Claude Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`) of
`phy_txtone_pwr.blood` against verbatim ROM `txtone_linear_pwr` and
`txiq_get_mis_pwr` disassembly: first pass CHANGES REQUESTED (HIGH: hi_bits
used measurement r1 instead of original a0; MEDIUM explicit shift/mask
parentheses; MEDIUM tests masked out high nibble). Fixed hi_bits to use
a0, added parentheses, asserted full CFG1 0x00280000 (a0=0) and added a0=2
case 0x10280000. Delta APPROVE WITH NOTES; low comment wording notes fixed
(tone_start sets then clears bit18; a0 shifted in place after first
measurement). Registers/masks, two iterations, zero denom replaced 1, signed
term and sign16 accumulate, cfg/cfg3 programming and delays matched.

New file `phy_txtone_pwr.blood`:
- `c6_rom_txtone_linear_pwr(ref_a,ref_b,delay,max_polls) -> Option<i32>`:
  two iterations of get_tone_sar_dout(2)+sar_sig_ref; zero out2 ->1; signed
  (out1<<10)/out2; sign16 accumulate; None timeout Blood addition.
- `c6_rom_txiq_get_mis_pwr(a0,a1,a2,ref_a,ref_b,delay,max_polls) ->
  Option<[u16;2]>`: CFG1 lower28 from ((-a1)<<10 &0x3FC00)|(a2>>2)|
  (a0<<26)|0x2C0000 preserving high nibble; CFG3 low2=a2&3; delay2;
  measure out1; CFG1 high nibble from (((~a0)&1)|(a0<<3))<<24 &0xF0000000
  with mask 0xF0FFFFFF; delay2; measure out2.
- TxtoneMock and tests (outputs 18432; CFG1 0x00280000 a0=0 and 0x10280000
  a0=2; 95 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 95
passed, 0 failed.
