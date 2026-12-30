# Architecture review 70: C6 ROM txcap/IQ-estimate/SAR-reference helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_rom_helpers.blood` against verbatim ROM disassembly of
`rom_set_txcap_reg`, `rom_iq_est_enable`, `rom_iq_est_disable`,
`rom_get_sar_sig_ref`, plus phy_i2c write helper lines and phyFuns slots:
first pass APPROVE WITH NOTES (low unused delays, low missing sign16/wrap
tests, note docs). Fixed delays field/branches, added negative sign16 and
wrap sar tests, reworded sar/txcap docs (caller reads ref halfwords; ROM extra
a1=1 not represented; short-buffer false). Delta APPROVE, no findings; one
low note still open (IQ test does not assert delay call count/order).
Unchecked external phy_i2c internals and Blood u32 shift semantics.

New file `phy_rom_helpers.blood`:
- `c6_rom_set_txcap_reg(buf,selector,max_polls) -> bool`: select even/odd
  bytes by category <=3/<=8/>8, merge even|(signed_odd<<4) &0xFF, write
  host 0x6b reg 2; false on short buffer/I2C failure.
- `c6_rom_iq_est_enable(a1,delay,max_polls) -> bool`: RMW 0x600A0470/0474
  masks, set/toggle bits 0/1 with 1us delay, bounded wait 0x600A04A0 bit16.
- `c6_rom_iq_est_disable(delay)`: clear bit1, 1us delay, clear bit0.
- `c6_rom_get_sar_sig_ref(a0,ref_a,ref_b) -> [i16;2]`: (a0+40)&0xFFFF,
  sign16 differences vs phy_param+0x1A/0x1C halfwords.
- RomHelperMock and tests (91 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 91
passed, 0 failed.
