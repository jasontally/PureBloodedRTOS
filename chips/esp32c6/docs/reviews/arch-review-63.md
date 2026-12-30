# Architecture review 63: C6 channel-to-frequency and NRX fixes

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_freq.blood` against verbatim ROM `chan_to_freq`/`nrx_freq_set`
disassembly: first pass CHANGES REQUESTED (MEDIUM: unsigned `/` instead of
ROM signed `div`, wrong for shift 25..31; LOW doc zero-freq disagreement;
LOW doc missing channel 0). Fixed `phy_nrx_freq_set_value` to divide as i32
and mask 24 bits, added shift-25 test (old 0x1900_0000, freq 2437 ->
0x19F5EA5D), documented zero-freq returns old unchanged and channel 0 -> 0x967.
Delta review APPROVE with no findings; verified signed division and test.

Fixes in `phy_freq.blood`:
- `phy_chan_to_freq`: corrected constants from wrong 0xF967/0xF9B4 to ROM
  MHz values 0x967/0x9B4 (channel 1 -> 0x96C, 6 -> 0x985, 13 -> 0x9A8,
  14 -> 0x9B4, >14 unchanged).
- `phy_nrx_freq_set_value`: replaces bits 0..23 with signed-division quotient
  `(0x50 << (select & 31)) / freq` masked 0x00FFFFFF; keeps bits 24..31.
- Removed mis-scaled duplicate `phy_mhz_to_ieee`; canonical
  `c6_phy_mhz2ieee` is in `phy_leaves.blood` (arch-review-62).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 81
passed after both fixes.
