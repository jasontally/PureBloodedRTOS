# Architecture review 130: C6 phy_rfcal_data_check_value

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_rfcal_value.blood` against docs/reviews/c6-rfcal-value-evidence.txt
(verbatim libphy phy_rfcal_data_check_value + recovery signature note).

Review 1 CHANGES REQUESTED: HIGH .L93 loop uses lbu unsigned in ROM for both
buf84..92 and phy_param+0xDC..0xE4, but Blood applied signed rfval_sx8. Fixed
to unsigned `.to_i32()` on both sides; added test c4 buf[84]=0xFF, pp[0xDC]=0
=> Some(1). Re-review APPROVE, no findings (zero-blocker/high/medium/low) for
changed region; prior review verified mode0 copy offsets, .L74/.L76/.L79
halfword loops, .L82/.L85/.L84 get_iq_value loops, .L89/.L91 signed lb loops,
thresholds >4 and count mask; helpers recovery/get_iq_value/abs_temp checked.

New file `phy_rfcal_value.blood`:
- `c6_rom_phy_rfcal_data_check_value(mode, src:[u8], mut buf:[u8],
  mut phy_param:[u8]) -> Option<u32>`
- rfval_le16/le16b/big/sx8 helpers
- copy/compare tests including high-bit unsigned .L93 case.
- Evidence docs/reviews/c6-rfcal-value-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 149
passed, 0 failed.
