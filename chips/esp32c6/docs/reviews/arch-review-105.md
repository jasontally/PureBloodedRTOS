# Architecture review 105: C6 channel-register helpers and set_chan_reg

Two fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`):

1. `phy_chan_reg.blood` 1-110 + test 180-214 against
   docs/reviews/c6-chan-reg-evidence.txt 1-198. Verdict APPROVE, no findings.
   Verified mac_tx_chan_offset low2 branches, bb_bss_cbw40_dig masks,
   wifi_fbw_sel clear/OR paths, cbw2040_cfg bit6, rom_bb_bss_cbw40 a0==0/1/3/
   other branches, set_rx_comp masks, constants and test register values.

2. `phy_chan_reg.blood` 1-214 against evidence 118-242 plus helpers
   phy_rom_helpers/phy_freq/phy_i2c. Verdict APPROVE WITH NOTES; no
   blocker/high/medium. Low notes: ROM calls bb_bss_cbw40/set_txcap_reg via
   rom_phyFuns slots (16/100) which table dump confirms 0x40002ed8/0x400041c8
   but not re-read in that chunk; test covers a0=2 path only, not a0=0/1/3 or
   false txcap return; nrx_freq_set return ignored (ROM sets nrx register).
   Verified set_rx_comp, rom_bb_bss_cbw40 branches, set_chan_reg order and
   byte conversion, test expected regs 4400=3,0900=0x120000,7C00=0,780C=0,
   981C=4,702C=0xE0,70A0=0xDA000000, I2C command 0x0531026B. Author validation:
   check ok, lint 0, 125 passed.

New file `phy_chan_reg.blood`:
- Constants C6_PHY_MAC_CHAN_OFFSET_REG=0x600A4400, C6_PHY_FBW_SEL_REG=0x600A0900,
  C6_PHY_CBW2040_REG=0x600A7C00, C6_PHY_FBW_CFG_REG=0x600A780C,
  C6_PHY_RX_COMP_0_REG=0x600A702C, C6_PHY_RX_COMP_1_REG=0x600A70A0.
- Functions c6_rom_mac_tx_chan_offset, c6_rom_bb_bss_cbw40_dig,
  c6_rom_wifi_fbw_sel, c6_rom_cbw2040_cfg, c6_rom_set_rx_comp,
  c6_rom_bb_bss_cbw40, c6_rom_set_chan_reg.
- ChanRegMock and integration test.
- Evidence docs/reviews/c6-chan-reg-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 125
passed, 0 failed.
