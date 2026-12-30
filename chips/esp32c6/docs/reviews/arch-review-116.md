# Architecture review 116: C6 set_rx_gain_cal_iq_new

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rxiq_cal.blood` against docs/reviews/c6-rxiq-cal-evidence.txt (verbatim
libphy set_rx_gain_cal_iq_new disassembly + C6_PHY_IQ_EST_2_REG + I2C mask
argument note).

Review 1 CHANGES REQUESTED: HIGH threshold was 0x10000 but ROM c.lui s10,0x1
gives 0x1000; MEDIUM documented do_print reaching get_rfcal a2 (debug gate
omitted in Blood helper). Fixed threshold to 0x1000 with doc updates and
boundary tests r490=0x00080000 (s3=0x1000 exit) / 0x0007F000 (s3=0xFE0
decrement); documented argument mapping.

Review 2 CHANGES REQUESTED: HIGH early exit did not end loop (ROM 0x262 jumps
directly to .L175 skipping s11 loop check); fixed with `if exit_early { done =
true }`; added mock tone_starts counter and assertions (early exit 3 vs 4
normal). Re-review APPROVE WITH NOTES; no blocker/high/medium findings. Low
notes: ROM a1=1 mask arg unused (mapping note), None read saved=0 documented,
tone_start counts rely on reviewed get_rfcal (two tones per call).

New file `phy_rxiq_cal.blood`:
- `c6_rom_set_rx_gain_cal_iq_new(a0_i2c, a1_tone, do_print, param_d0,
  param_10, delay_us, max_polls) -> Option<u16>`
- RxiqCalMock and default/early/ boundary/high/I2C tests.
- Evidence docs/reviews/c6-rxiq-cal-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 137
passed, 0 failed.
