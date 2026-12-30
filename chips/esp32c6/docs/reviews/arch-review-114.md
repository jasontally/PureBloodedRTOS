# Architecture review 114: C6 rfcal_rxiq_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rfcal_rxiq.blood` lines 1-133 against docs/reviews/c6-rfcal-rxiq-evidence.txt
lines 1-97 (verbatim libphy rfcal_rxiq_new + existing ram_start_tx_tone_step
and ram_stop_tx_tone wrappers) and phy_rxiq_cover.blood lines 24-57.

First review CHANGES REQUESTED: high finding that `lui 0x20000` sets bit29
(0x20000000), not bit17; low finding that vendor passes incoming a1/a2 to
start_tx_tone_step, Blood hardcoded 0. Fixed: bit29 constant/doc, explicit
a1_tone/a2_tone parameters passed to start tone, doc wording corrected, test
asserts swap 0x305F0000 success / 0x20000000 timeout. Re-review APPROVE WITH
NOTES: only low note that stop_tx_tone wrapper takes no arg; verified RAM
routine ignores a0 and doc updated. Re-reviewed fresh after doc change:
APPROVE WITH NOTES, no blocker/high/medium findings; verified swap RMW bit29
then clear bit30, start tone (1,a1,a2,0,0,0), cover call, stop tone, output
order, test cfg0=3/cfg1=0/cfg2=0/cfg3=0 and timeout None still stops tone.

New file `phy_rfcal_rxiq.blood`:
- `c6_phy_rfcal_rxiq_new(a0_init, a1_tone, a2_tone, delay_us, max_polls) -> Option<[i8;2]>`
- RfcalRxiqMock and success/timeout tests.
- Evidence docs/reviews/c6-rfcal-rxiq-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 135
passed, 0 failed.
