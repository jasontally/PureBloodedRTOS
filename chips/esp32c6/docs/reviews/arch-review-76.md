# Architecture review 76: C6 pbus readback and loopback helpers

Fresh Claude Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_pbus_rd.blood` against verbatim `ram_pbus_rd_addr`/`ram_pbus_rd_shift`
disassembly + rodata relocations, ROM `rom_pbus_rd`/`rom_loopback_mode_en`:
APPROVE WITH NOTES, no blocker/high/medium findings. Address and shift
mappings matched all selector/a1 branches (0x920/0x914/0x918/0x91c/0x924;
shift table values 18/9/0 per selector/a1; sel5=9; >5=0), pbus_rd mask/shift/
u16 truncation matched, loopback block 0x67 reg0 bits6..6 + set_txclk/
set_rxclk and returned write status matched documented stricter behavior.
Low note: document Blood helper's first-arg block-address convention vs ROM
extra a1=1; added one-line comment. Mock command/status constants confirmed
only by passing run (97/97).

New file `phy_pbus_rd.blood`:
- `c6_phy_pbus_rd_addr(selector,a1)` / `c6_phy_pbus_rd_shift(selector,a1)`.
- `c6_rom_pbus_rd(selector,a1) -> u16`: read mapped register, extract 9-bit
  field.
- `c6_rom_loopback_mode_en(on,max_polls) -> bool`: I2C block 0x67 write then
  set_txclk_en/set_rxclk_en.
- PbusRdMock and tests (97 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 97
passed, 0 failed.
