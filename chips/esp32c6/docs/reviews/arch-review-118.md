# Architecture review 118: C6 RAM IQ estimator, dc_iq_est_new, rxdc_est_min_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rx_est_new.blood` lines 1-284 against docs/reviews/c6-rx-est-new-evidence.txt
lines 1-283 (verbatim libphy ram_iq_est_enable, dc_iq_est_new,
rxdc_est_min_new + existing c6_phy_force_rx_gain_trig and c6_rom_linear_to_db).
Verdict APPROVE WITH NOTES; no blocker/high/medium findings. Low note: slot
0xA4 g_phyFuns target for disable assumed c6_rom_iq_est_disable. Verified
against ROM: phyFuns table base 0x4087f954 + 0xA4 = 0x4087f9f8 contains
0x40005dce = rom_iq_est_disable (nm). Info: exit-check order differs but same
outcome. Verified all register masks, bit16 status poll, counter increment
condition `!(69 < v)`, shift 4/6, signed divides, wrapping squares/high >>4,
clamp, linear_to_db+8>>4, samples guard, and rxdc acceptance/exit/56 rules.
Test vectors traced: ready/counter/timeout; low (8,6,23), samples=1 low
(7,0,15)/high (31,0,13); rxdc (8,6,23), 8-loop (0,0,56), skip-seed
(5,6,56) p1a2=3, a4=1 (8,6,23) p1a2=3.

New file `phy_rx_est_new.blood`:
- `c6_phy_ram_iq_est_enable(a1, delay_us, max_polls) -> Option<u16>`
- `c6_phy_dc_iq_est_new(samples, high, delay_us, max_polls) -> Option<IqEstNewResult>`
- `c6_phy_rxdc_est_min_new(samples, high, param_1a2_in, param_1a4, out_in,
  delay_us, max_polls) -> Option<IqEstNewResult>`
- EstNewMock and all path tests.
- Evidence docs/reviews/c6-rx-est-new-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 138
passed, 0 failed.
