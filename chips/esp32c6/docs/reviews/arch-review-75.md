# Architecture review 75: C6 TX power attenuation search

Fresh Claude Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`) of
`phy_power_atten.blood` against verbatim ROM `get_power_atten` disassembly:
APPROVE WITH NOTES, no blocker/high/medium findings. Argument mapping, 6
attempt loop, tone step args (1,a0,zext8(s10),0,0,0), 2us delay, power_db >>2
sign16 a7, a6_u/s11, previous-attempt adjustment condition and sign16(t3-20),
early return (a6_u+3)&FFFF<=6 -> cur_s10, update base+a6 or signed (s11*3)/4,
sign16 clamp 0..120, attempt counter/limit return next_raw, and state carry
all matched. Notes recorded (non-blocking): trailing Some(s10) unreachable
(grammar keeps it), explicit refs/delay/max_polls are Blood forwarding
additions for get_power_db, a4 debug print omitted and documented. Tests
confirmed only by passing run (96/96); signed division/truncation assumed.

New file `phy_power_atten.blood`:
- `c6_rom_get_power_atten(a0,a1,a2,a3,_a4,ref_a,ref_b,delay,max_polls) ->
  Option<i32>`: full iterative attenuation search; None on power_db timeout
  (Blood addition).
- PowerAttenMock and tests (Some(0), Some(120), Some(0) paths; 96 total
  workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 96
passed, 0 failed.
