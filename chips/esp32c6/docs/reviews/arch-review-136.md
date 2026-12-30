# Architecture review 136: libphy pwdet slot overrides for C6 PHY init

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_pwdet_cal.blood` lines 1-175/330-355, `phy_txtone_pwr.blood` lines 75-135,
and test-mock diffs in 12 other chip files against
`docs/reviews/c6-ram-pwdet-evidence.txt` (verbatim libphy phy_pwdet.o
`ram_pwdet_wait_idle`, `ram_pwdet_tone_start`, `ram_read_sar_dout`, and
phy_get_romfunc_addr slot stores 36/40/44).

Root cause found on hardware: DeviceVerify boot logged phy_init=0; temporary
serial stage markers showed `c6_rom_pwdet_ref_code` failing (P2). The old
wrappers ported standalone ROM pwdet functions: wait checked bits 26:24,
tone_start omitted APB SARADC bit29 and always cleared tone bit18, and
read_sar_dout returned 8 single-field halfwords. `register_chipv7_phy` calls
`phy_get_romfunc_addr`, which installs libphy overrides at g_phyFuns slots
36/40/44 that wait bits 16:14, conditionally clear tone bit18 when
phy_param+0x1A1 is nonzero, and return 16 halfword pairs via
`(v>>1)&0x1FFF`, `(v>>17)&0x1FFF`. After fix hardware boot reports phy_init=1
status=1 flags=26269352 cal0=89 cal1=1, bt_bb_init=1, ble_mac_tx=1, silent=1,
flac_sweep=1, lp_core=1, no panic/WDT/backtrace; 60 s port gate passed.

Core review: APPROVE WITH NOTES. Verified new wrappers match disassembly,
get_tone_sar_dout sums buf[1], direct ROM wrappers stay documented distinct,
phy_txtone_pwr expected CFG1 bit18 set with param_1a1=0. Documented gaps:
vendor temporary phy_param+0x1A1=1 window inside tx_pwctrl_init_cal_new is
not threaded, so tone bit18 stays set during that calibration (medium
documented gap accepted by reviewer; hardware PHY init passed; upgrade path
is to pass real param_1a1 from caller); Blood returns None on tone-start
timeout and bounds wait_idle (stricter than ROM, low).

Mock review: APPROVE WITH NOTES. All observed diffs are test-only mock updates
(status 0x0701C000 satisfies both bit ranges, SAR word0 0x00C80000 gives high
field 100 from prior word1 100); no production changes in those files. Low
cosmetic indentation notes in phy_math.blood:122 and phy_power_atten.blood:87
left unchanged.

Files changed:
- `chips/esp32c6/phy_pwdet_cal.blood`: added libphy ram_pwdet_wait_idle,
  ram_pwdet_tone_start, ram_read_sar_dout; get_tone_sar_dout uses them; test.
- `chips/esp32c6/phy_txtone_pwr.blood`: test expectation bit18 set.
- 12 other chip test-mock updates only.
- `chips/esp32c6/docs/reviews/c6-ram-pwdet-evidence.txt`.

Evidence: root `blood check .` ok; `blood lint .` 0 findings; `blood test .`
382 passed 0 failed; riscv32imac DeviceVerify build/flash/boot and 60 s gate
recorded in apps/PureBloodedDeviceVerify/docs/reviews/c6-phy-hardware-evidence.txt.
