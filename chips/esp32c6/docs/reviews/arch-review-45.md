# Architecture review 45: PHY RF PLL/SDM frequency synthesis and calibration

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5/low`):

1. Full review of `phy_rfpll.blood` (1-314) and `modem_clock.blood` (1-64):
   APPROVE WITH NOTES. One MEDIUM: comment said PMU_RF_PWC bits 28..31 while
   mask 0xFC000000 sets bits 26..31 (bit26 RSTB, bit27 XPD_PERIF_I2C, bits
   28..31 TXRF/RFRX/CKGEN/PLL). Notes: write_pll_cap passed up to 8 bits to a
   1-bit field; pow=0 unguarded; 5GHz branch returns false (not ported).
   Reviewer hand-verified SDM packing/wrap/64-bit division, register sequences,
   cap scan/average, mock tests, and modem RMW sequence.
2. Delta review (modem_clock 1-64, phy_rfpll 15-30, 85-100, 275-305):
   APPROVE WITH NOTES. All prior MEDIUM/LOW findings resolved: comment/constant
   now match bits 26..31 (`C6_PMU_RF_PWC_ENABLE_MASK`), write_pll_cap masks to
   `(u >> 8) & 1` with a 0x123 test, pow nonzero contract documented.
3. Follow-up read of phy_rfpll lines 1-30 confirmed the pow contract note.

Changes:
- `phy_rfpll.blood`: pure-Blood ports of C6 ROM/libphy RF PLL/SDM path:
  - `phy_rfpll_sdm_bytes` (`ram_rfpll_set_freq` math: 3*band divider, signed
    64-bit offset term, 32-bit wrap freq<<20 with carry, -0x01000000, 5-byte
    pack), tests for band 1/2/3 and pow/offset.
  - `c6_rfpll_write_sdm` (SDM 0x63 reg0 bit3 clear, payload bytes 3..0 to regs
    3..6, bit3 set), `c6_rfpll_restart_cal` (PLL 0x62 reg0 bits 5/6 sequence),
    `c6_rfpll_wait_cal_end` (PLL reg7 bit1 poll, 20 us delay, bounded).
  - `c6_rfpll_read_pll_cap`/`c6_rfpll_write_pll_cap` (PLL reg5 + reg7 bit2;
    reg1 + reg2 bit4), `c6_rfpll_cap_init_cal` (two-pass +/-10 scan, average,
    return (cap<<16)|avg).
  - `c6_rfpll_set_freq` (PLL reg0xb bit6 clear -> SDM -> restart -> wait ->
    cap init), `c6_rfpll_set_channel` (chan_to_freq, 5GHz branch rejected,
    NRX divider write).
  - Fake Mmio layer + tests for SDM/restart/wait, cap averaging/high byte, and
    channel sequence.
- `modem_clock.blood`: `c6_modem_phy_enable` now sets PMU_RF_PWC bits 26..31
  (0xFC000000) via `C6_PMU_RF_PWC_REG` (0x600B0154) so TXRF/RFRX/CKGEN/PLL
  analog I2C blocks are powered; register constant test added.

Evidence:
- `blood-dev-new test --frozen`: 57/57 passed; check ok; lint 0 findings.
- Hardware probe steps on real C6: pre sdm0=91 pll7=3; write_sdm=1 sdm3=30
  sdm6=6; restart=1 pll0=112; wait=1 pll7=2 pllc=8; cap=0; cap_init=0;
  set_channel=1 nrx=385886473 (0x17002909 = channel 6 freq 0xF985); panic=0.
- Cold test (forced PMU_RF_PWC=0x0C000000): c6_modem_phy_enable -> 0xFC000000,
  pll0=112, set_channel=1 sdm6=6 nrx=385886473; panic=0. This fixed the earlier
  cold failure where PLL/SDM/TXRF reads returned 0.
