# Architecture review 133: C6 phy_get_mac_addr leaf

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_mac_leaf.blood` lines 1-21 against docs/reviews/c6-mac-leaf-evidence.txt
lines 1-31 (verbatim libphy phy_get_mac_addr). Verdict APPROVE WITH NOTES; no
blocker/high/medium. Low notes: doc says sp[0..6] whereas buffer base is sp+8
(mapping relative indices correct: out[i]=buf[5-i]); external
esp_phy_efuse_get_mac assumed to fill six bytes (callee outside evidence).
Verified output reads 13(sp)->out0 ... 8(sp)->out5 = reverse of 6 bytes; test
[1..6]->[6..1].

New file `phy_mac_leaf.blood`:
- `c6_rom_phy_get_mac_addr(efuse6:[u8;6]) -> [u8;6]` reversing bytes.
- test.
- Evidence docs/reviews/c6-mac-leaf-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 152
passed, 0 failed.
