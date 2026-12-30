# Architecture review 128: C6 byte_to_word, set_mac_data, get_xtal_freq

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_register_xtal.blood` lines 1-109 against docs/reviews/c6-register-xtal-evidence.txt
lines 1-86 (verbatim ROM phy_byte_to_word + libphy phy_set_mac_data +
phy_get_xtal_freq). Verdict APPROVE WITH NOTES; no blocker/high/medium.
Low note: mac test asserts endpoints only (out[5..10] not individually
asserted; copy is verified against disasm). Verified byte_to_word LE shifts;
set_mac_data word LE bytes0..3 + explicit mac8 bytes4..11; get_xtal_freq
mapping 32->2/26->1/else0 at +0x51, 0x60096130 low byte=(x-1)&0xFF, return low;
three test cases arithmetic correct.

New file `phy_register_xtal.blood`:
- `c6_rom_phy_byte_to_word([u8;4]) -> u32`
- `c6_rom_phy_set_mac_data(word, mac8) -> [u8;12]`
- `c6_phy_get_xtal_freq(xtal_mhz) -> XtalFreqResult`
- XtalMock and tests.
- Evidence docs/reviews/c6-register-xtal-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 147
passed, 0 failed.
