# Architecture review 97: C6 wr_rx_gain_mem

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rx_gain_mem.blood` lines 1-193 against `docs/reviews/c6-wr-rx-gain-evidence.txt`
lines 1-321 (verbatim libphy wr_rx_gain_mem + phy_rx_gain.o .rodata). First
pass CHANGES REQUESTED: HIGH that s10 advance condition was inverted. Fixed to
`!(s9 < sum) && s10 != 7u32`, matching blt s9,a5 skipping the advance. Delta
APPROVE WITH NOTES; added flag_s5=true test (count54, roots 0x1234/0x5678,
mode1) verifying g0=0x9E200000, g1=0x42163480, g2=0xFC, ctrl=0xABCC2800,
return Some(54), and renamed test to cover both paths. Reviewer noted carried
contracts (param_2/param_d4 explicit phy_param values; xpd_rx_on param_2;
pbus debugmode helper contract) and helper bodies verified in their own
reviews. Author validation: check ok, lint 0, 117 passed.

New file `phy_rx_gain_mem.blood`:
- Constants Y [11,10,6,6,6,6,8,0], X [3,8,8,8,8,8,8,8], Z [0x40..0x7f], T[7].
- `c6_rom_wr_rx_gain_mem(mode,count,table85,aux_pairs,dco_pair,roots,flag_s5,
  param_2,param_d4,delay,max_polls) -> Option<u32>`: pbus debug, xpd_rx_on,
  clocks; flag-dependent a5 build/lookup/aux-or-roots/dco packing into
  write_gain_mem_new; cleanup clocks/xpd/work; guards count>85/s9>41.
- WrRxMock tests for table path and flag-true path.
- Evidence `docs/reviews/c6-wr-rx-gain-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 117
passed, 0 failed.
