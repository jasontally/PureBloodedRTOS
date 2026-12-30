# Architecture review 86: C6 rfcal_pwrctrl_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_pwrctrl_cal.blood` lines 1-193 against `docs/reviews/c6-pwrctrl-evidence.txt`
lines 1-310 (verbatim libphy rfcal_pwrctrl_new and ROM get_power_db), plus
helper mappings for c6_phy_sign8, c6_rom_ram_start_tx_tone_step,
c6_rom_get_power_db, and c6_phy_ram_stop_tx_tone. Verdict: APPROVE WITH NOTES,
no blocker/high/medium. Verified outer loop, adjacent-delta accumulation,
0..100 tone clamp, tone args, two power reads, (sum+4)>>3 clamp, +/-24 t3 clamp,
all accept/adjust branches including s5/t3 cases, L143 s6 update mod 2^16,
10-attempt bound, final sext8(s0-offset) with -24 clamp, and stop-tone/None
behavior. Low notes: 4-entry array limit only documented (should use
`requires count <= 4` when contracts added); count=0 ROM return value 1 not
modelled (output unaffected); debug printf omitted; mock Mmio-to-132 derivation
not re-derived (test passes). Author validation: check ok, lint 0, 107 passed.

New file `phy_pwrctrl_cal.blood`:
- `PwrctrlCalResult { target:[u8;4], out:[u8;4] }`
- `c6_rom_rfcal_pwrctrl_new(tone_amp,target_in,count,offset,out_in,power_offset,
  sar_offset,debug,ref_a,ref_b,delay,max_polls) -> Option<PwrctrlCalResult>`:
  faithful step loop with 4-entry specialization; None on bounded
  get_power_db timeout after stop tone.
- PwrctrlMock and zero-delta test ([33] -> out [0]).
- Durable evidence `docs/reviews/c6-pwrctrl-evidence.txt`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 107
passed, 0 failed.
