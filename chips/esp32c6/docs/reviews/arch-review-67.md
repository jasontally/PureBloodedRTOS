# Architecture review 67: C6 pbus DCO/XPD and txcal work mode

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_pbus_init.blood` against verbatim ROM `pbus_set_dco`/`txcal_work_mode`
and libphy `ram_pbus_xpd_rx_on`/`ram_pbus_xpd_tx_on` disassembly: first pass
CHANGES REQUESTED (HIGH: DCO `.rodata` bytes 00 01 repeated are little-endian
halfwords 0x0100=256, not 1; MEDIUM: txcal indirect slot132 mapping needed
evidence). Fixed DCO arrays to 256 and test expected last force-test
`0x1400C`; added table evidence that `rom_phyFuns` global points to table
0x4087f954, `phy_get_romfuncs` returns it, and `phy_get_romfunc_addr` stores
`ram_pbus_xpd_rx_on` into offset 132 of that table; updated doc with base ROM
slot `rom_pbus_xpd_rx_on` and PHY-init override. Delta APPROVE WITH NOTES,
then remaining tail lines read and APPROVE WITH NOTES; medium resolved, low
notes: raw bytes/disasm of table pointer in evidence prose only and PHY-init
call order not independently proven; both out of code scope.

New file `phy_pbus_init.blood`:
- `c6_phy_pbus_set_dco(vals, max_polls) -> bool`: four bounded
  `c6_phy_pbus_force_test` calls (2,1,v0),(3,1,v1),(2,2,v2),(3,2,v3).
- `c6_rom_pbus_xpd_rx_on(a0, param_2, max_polls) -> bool`: seven force-test
  calls (4,1,0),(4,2,1),(5,1,0),(0,1,64),(0,2,param_2),(1,1,393),(1,2,a0).
- `c6_rom_pbus_xpd_tx_on(a0, a1, delay_us, max_polls) -> bool`: full vendor
  sequence with DCO `[0x0100;4]`, two 20us delays, final
  (5,1,(a0+448)&0xFFFF).
- `c6_rom_txcal_work_mode(param_2, delay_us, max_polls) -> bool`:
  `ram_stop_tx_tone`, `set_txclk_en(false)`, xpd_rx_on(0), pbus workmode.
- `PbusInitMock` fake Mmio and tests (expected 0x1400C, 0x10044, 0xF014,
  force-mode bit 0x08000000, poll counts; 86 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 86
passed, 0 failed.
