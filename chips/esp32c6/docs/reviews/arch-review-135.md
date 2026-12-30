# Architecture review 135: C6 register_chipv7_phy orchestration

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `chips/esp32c6/phy_register_chip.blood` (369 lines), modified
`chips/esp32c6/phy_freq_leaves.blood` (109 lines), and
`chips/esp32c6/docs/reviews/c6-register-chip-evidence.txt` in three chunks.

Chunk A (`phy_freq_leaves` 1-109, `phy_register_chip` 1-145, evidence 1-279):
APPROVE WITH NOTES, no blocker/high/medium. Verified ROM
`phy_en_hw_set_freq` clear mask 0xFBFFFFFF (bit26) and test; default init
bytes; start sequence; p25/init-param copy gating. Notes: documented
fail-closed `i2c_master_reset` early exit; wrapper `phy_rfcal_data_check`
argument order not independently re-read; ROM freq_module_resetn evidence
outside file (already reviewed in arch-review-131).

Chunk B first pass (`phy_register_chip` 135-270, evidence 180-285):
CHANGES REQUESTED MEDIUM at slot80 I2C read call third argument; LOW strict
`.None` deviation evidence record. Fix: documented at call lines 221-225 and
evidence note 15 that vendor `(a0=0x63,a1=1,a2=0)` follows the same mapping as
reviewed `c6_phy_wait_i2c_sdm_stable` -> `c6_phy_i2c_read_reg(0x63,1,max_polls)`
where max_polls is Blood's bounded wait argument; evidence note 16 records
strict fail-closed deviation. Fresh re-review: APPROVE WITH NOTES, prior medium
resolved; low note mode!=1 guard checked against earlier disasm 0x158-0x160
(`lbu p25; bnez skip; beq s5,1 skip`).

Chunk C first pass (`phy_register_chip` 255-365 mock/tests): CHANGES REQUESTED
MEDIUM because `.None` arms asserted a debug register that was always 0. Fix:
both `.None` arms `assert false`; mock `freq_ctrl` starts 0xFFFF_FFFF so final
mask check `0x1C000000` is meaningful; evidence notes 17/18 document crystal
mapping (26->param_51=1) and mock ready values. Fresh re-review: APPROVE WITH
NOTES; fixes pass; low notes only (flag bit expectations come from reviewed
wrappers; mode1 test could also assert cal_data[12..] bytes).

Files:
- `chips/esp32c6/phy_register_chip.blood`: `c6_phy_register_chipv7_phy` with
  explicit PhyParam, optional init data, 440-byte cal_data, mode, xtal, mac8;
  default init data, rf_init conversion/apply, mode 0/1/2 cal check/recovery/
  backup, channel offset, final restore; RegPhyMock and two tests.
- `chips/esp32c6/phy_freq_leaves.blood`: added `c6_rom_phy_en_hw_set_freq`
  (ROM clear mask 0xFBFFFFFF) and test.
- `chips/esp32c6/docs/reviews/c6-register-chip-evidence.txt`: disassembly and
  mapping notes 1-18.

Evidence: check chips/esp32c6 ok; lint 0 findings; test chips/esp32c6 156
passed, 0 failed.
