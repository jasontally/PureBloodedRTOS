# Architecture review 64: C6 set_rf_freq_offset and set_channel_rfpll_freq

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_rfpll.blood` against verbatim ROM `set_channel_rfpll_freq`,
`set_rf_freq_offset`, `set_rfpll_freq`, `chan_to_freq`, `nrx_freq_set`,
`ram_set_chan_freq_sw_start`, `freq_chan_en_sw` disassembly: first pass
CHANGES REQUESTED (MEDIUM doc/code mismatch: PLL failure path skipped NRX
write though doc and ROM say unconditional; LOW tail-call doc wording; LOW
rom_phyFuns slot identity doc). Fixed: `c6_rfpll_set_channel` now calls NRX
unconditionally on both paths and returns PLL ok status; added RfpllMock
`fail` injection and failure-path test (PLL fails, NRX still 0x1000_083D);
doc clarified set_rf_freq_offset call/return and explicit pow, and slot 0x14
of rom_phyFuns; noted ROM returns frequency vs Blood bool. Delta review
APPROVE WITH NOTES; notes were unchecked dependencies outside scope
(phy_get_romfunc_addr slot identity, provide fresh-state semantics, constant
definitions), no behavioural findings.

New/changed in `phy_rfpll.blood`:
- `c6_phy_set_rf_freq_offset(band, freq, offset, pow, delay, max_polls) -> bool`:
  calls `c6_rfpll_set_freq(freq, band, offset, pow, ...)`.
- `c6_rfpll_set_channel`: channel -> `phy_chan_to_freq`; field =
  `(freq - 0x960) & 0xFFFF`; <=0x54 calls
  `c6_phy_freq_set_chan_sw_start(field, ...)` (switch-start, no PLL/SDM);
  else calls switch helper; both paths call `c6_phy_nrx_freq_set(freq)`;
  returns switch/PLL success.
- RfpllMock gained `ctrl`, `busy`, `fail` state and `ctrl()`/`set_fail()`;
  tests cover channel 6 switch branch (ctrl field 0x1280, no SDM writes,
  NRX 0x1000_0867), channel 2485 PLL branch (SDM regs 0x1F/0xB7/0xCB/3,
  NRX 0x1000_083D), and PLL failure still updates NRX.
- SDM test comment/value corrected 0xF985 -> 0x985.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 81
passed, 0 failed.
