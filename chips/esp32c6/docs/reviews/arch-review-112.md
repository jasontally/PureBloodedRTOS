# Architecture review 112: C6 rxiq_get_mis_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rxiq_mis.blood` lines 1-156 against docs/reviews/c6-rxiq-mis-evidence.txt
lines 1-233 (verbatim libphy rxiq_get_mis_new + ROM rom_iq_est_enable/disable)
and phy_rom_helpers.blood lines 34-72. Verdict APPROVE WITH NOTES; no blocker,
high, medium, or low findings in phy_rxiq_mis.blood. Only note: ROM estimator
poll bounded by max_polls is a documented intended difference (helper in
phy_rom_helpers.blood already reviewed). Verified enable mask
(1<<(a0&31))&0xFFFF, register mapping 0x478 QR / 0x47C QI / 0x480 II / 0x484
IR, arithmetic shift a0-2 masked to 5 bits, wrapping i64 algebra P=rb^2+ra^2
(0->1), N1/N2, <<9/<<10, signed division and ((sign8(q)+1)>>1) outputs,
P never -1 proof (2^64-1 = 3 mod 4; sums of two squares mod 4 in {0,1,2}),
positive vector [30,39], negative vector [-51,52], timeout None with disable,
debug print omission documented.

Prior fresh Haiku review of this file found two low items: negative test case
missing and unreachable MIN/-1 guard. Both were fixed (negative vector added;
guard removed with proof comment) and the file was re-reviewed fresh above.

New file `phy_rxiq_mis.blood`:
- `c6_rom_rxiq_get_mis_new(a0, delay_us, max_polls) -> Option<[i8;2]>`
- RxiqMisMock and positive/negative/timeout tests.
- Evidence docs/reviews/c6-rxiq-mis-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 133
passed, 0 failed (includes next wip file in tree; this file's test passes).
