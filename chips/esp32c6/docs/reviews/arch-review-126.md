# Architecture review 126: C6 get_temp_init_new and rf cal version

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_init_leaves.blood` lines 1-117 against docs/reviews/c6-init-leaves-evidence.txt
lines 1-47 (verbatim get_temp_init_new + phy_get_rf_cal_version) and
c6_tsens_temp_read_new / I2C helper code. Verdict APPROVE WITH NOTES; no
findings. Notes: mock returns 0x00050000 for any read cmd (acceptable for one
block0x69 reg6 path); match arms no semicolon consistent style. Verified
a1!=0 copies temp low16 to +0x12E/+0x48, +0x12E->+0x4 always, a0!=0 copies to
+0x130, None on tsens read failure documented; rf_cal_version returns 345;
master1 for block0x69 conf2=4; all three test traces 35/77/55/99 paths.

New file `phy_init_leaves.blood`:
- `c6_rom_get_temp_init_new(a0,a1,param_12e_in,param_48_in,param_130_in,
  max_polls) -> Option<TempInitResult>`
- `c6_phy_get_rf_cal_version() -> u32` (345)
- InitLeafMock and tests.
- Evidence docs/reviews/c6-init-leaves-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 145
passed, 0 failed.
