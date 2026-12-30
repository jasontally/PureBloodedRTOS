# Architecture review 59: complete C6 rf_init and arch-review-52 gap closure

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_rf_init.blood` lines 1-120 against full libphy `rf_init` disassembly:
first pass CHANGES REQUESTED, with a claimed HIGH on the 0x69 read-register-
mask argument order plus medium notes. The HIGH was refuted with ROM
`rom_i2c_readReg_Mask` disassembly and `phy_i2c.blood` helper excerpts
(vendor a0=0x69,a1=0,a2=4,a3=3,a4=0; Blood `(0x69, 4, 3, 0)` matches after
reviewed helper drops host slot a1); the medium callee-store/tail-arg notes
were closed with `/tmp/c6_ref_rfinit_add.txt` and `phy_freq_rf.blood`
arch-review-58. Delta review APPROVE WITH NOTES; final note (callee stores
to phy_param, state mirrors them) applied as doc wording; source cross-check
complete.

Completed `c6_phy_rf_init` (replaces `c6_phy_rf_init_prefix`):
- `PhyRfInitState` now carries `p_51`, `p_19b`, and `flags_a4` (bit5 0x20
  freq table done; bit23 0x00800000 RC calibration done).
- `c6_phy_rf_init(prior, delay_us, max_polls) -> Option<PhyRfInitState>` runs
  the full vendor order through the SAR2 check and then the
  `c6_phy_set_chan_freq_hw_init(2, 4, p_19b, p_51, freq_done, ...)` tail,
  setting state flags after RC/freq success.
- Doc documents stricter failure return behavior and vendor callee stores.
- **Closes open HIGH gap recorded in arch-review-52** (missing
  `set_chan_freq_hw_init(2,4)` tail); arch-review-58 added the tail chain.

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 75
  passed, 0 failed.
- Hardware probe on C6: `rfinit2=some flags=8388640` (0x800020 both done
  bits), `p51=0`, `p19b=0`, `e9=29`, `p196=120`, `panic=0`; analog cleanup
  then final DeviceVerify image restored: `screen=368x448`,
  `bt_bb_init=1`, `ble_mac_tx=1`.
- Next: `bb_init` (TX DC/IQ/power calibration chain) and
  `register_chipv7_phy`; then DeviceVerify full PHY enable integration.
