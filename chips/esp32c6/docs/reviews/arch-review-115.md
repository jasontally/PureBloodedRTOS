# Architecture review 115: C6 get_rfcal_rxiq_data_new

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_get_rfcal.blood` lines 1-206 against docs/reviews/c6-get-rfcal-evidence.txt
lines 1-188 (verbatim libphy get_rfcal_rxiq_data_new + c6_rom_abs_temp wrapper
+ phy_get_data_sat definition) and phy_rfcal_rxiq.blood lines 15-24 signature.
Verdict APPROVE WITH NOTES; no blocker/high/medium findings. Notes: vendor
sign8 on Q before get_data_sat is a no-op for the reachable i8 range; debug
print/unbounded wait omissions documented. Verified iteration 0 accumulates,
iterations >0 compare abs_temp<=1 both I/Q, early settle sign8((new+ref+1)>>1)
and (new+ref+1)>>1, sign16 accumulation, 4-sample sign8((sum+2)>>2) and
(sum+2)>>2, clamps +/-31/63 and packing. Hand-checked test vectors: constant
mock 0x1FC1=8129 idx2; mode1 average sums -62/-48 -> -15/-12 -> 0xF1F4=61940
idx4; timeout None idx1. Unchecked: mock per-call rfcal outputs rely on
reviewed rfcal/cover/mis helpers.

New file `phy_get_rfcal.blood`:
- `c6_phy_get_rfcal_rxiq_data_new(a0_tone, a1_tone, delay_us, max_polls) -> Option<u16>`
- GetRfcalMock and settle/average/timeout tests.
- Evidence docs/reviews/c6-get-rfcal-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 135
passed, 0 failed.
