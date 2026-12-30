# Architecture review 129: C6 calibration data helpers

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_cal_data.blood` lines 1-123 against docs/reviews/c6-cal-data-evidence.txt
lines 1-178 (verbatim phy_rfcal_data_sub, rf_cal_data_backup,
rf_cal_data_recovery, phy_rfcal_data_check + phy_set_mac_data reference).
Verdict APPROVE WITH NOTES; no blocker/high/medium. Low note: backup discards
short-buffer false from sub and returns 0, matching ROM return0/unchecked; doc
gap only. Verified sub loop 106 words offset12..432 LE modes; backup call/0;
recovery 244-byte copy src+176->+0xA4 and halfwords src+38/40 -> +0x1A/+0x1C
with guards; rfcal check first12 via set_mac_data, 109-word checksum sum 0..432,
~sum, flag0 write at436..439 return0, flag!=0 diff snez Some(1/0); test traces
including verify same word returns0, changed word returns1.

New file `phy_cal_data.blood`:
- `c6_rom_phy_rfcal_data_sub(mode, mut buf:[u8], mut words:[u32;106]) -> bool`
- `c6_rom_rf_cal_data_backup(mut buf, mut words) -> u32`
- `c6_rom_rf_cal_data_recovery(src:[u8], mut phy_param:[u8]) -> bool`
- `c6_rom_phy_rfcal_data_check(flag, mut buf:[u8], word, mac8) -> Option<u32>`
- tests for all paths.
- Evidence docs/reviews/c6-cal-data-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 148
passed, 0 failed.
