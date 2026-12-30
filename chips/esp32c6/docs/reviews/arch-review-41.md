# Architecture review 41: PHY channel-to-frequency and NRX divider helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`):
APPROVE WITH NOTES. No blocker/high/medium code findings. Medium note on
author probe description: nrx=385886473 is 0x17002909 (top byte 0x17 shift 23,
divisor 0x2909=10505), matching the implementation formula; author's earlier
"divisor 9" wording was wrong and is corrected here. Low notes: channel 0
case follows ROM formula 0xF967 but untested against ROM; shift>=24 overflow
edge untested; write_chan_freq covered indirectly through hardware probe.

Changes:
- `phy_freq.blood`: pure-Blood `phy_chan_to_freq` (ROM chan_to_freq: 1..13 =
  5*n+0xF967, 14=0xF9B4, >14 unchanged), `phy_nrx_freq_set_value` (keeps bits
  24..31, divisor=(0x50 << (select&31))/freq masked 16 bits, freq 0 no-op),
  `c6_phy_nrx_freq_set` (0x600A7848), and `c6_phy_write_chan_freq` (channel ->
  freq, minus 0x60 as 8-bit switch field via c6_phy_freq_chan_en_sw); tests.

Evidence:
- `blood-dev-new test --frozen`: 49/49 passed; check ok; lint 0 findings.
- Hardware probe after c6_modem_phy_enable: write_chan_freq(6) +
  nrx_freq_set(freq6=63877) gave nrx=385886473 (0x17002909), ctrl=1107300992,
  no panic.
