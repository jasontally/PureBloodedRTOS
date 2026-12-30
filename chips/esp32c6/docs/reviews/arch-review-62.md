# Architecture review 62: C6 PHY leaf helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_leaves.blood` against verbatim ROM disassembly of `set_txclk_en`,
`txbbgain_to_index`, `index_to_txbbgain`, `mhz2ieee` and the 5-entry
index-to-gain table: APPROVE WITH NOTES. All register/masks, gain mappings,
signed division and sign-extension semantics matched. Two low notes fixed:
removed stray empty doc line and added tests for the `freq > 2484` branch
(`mhz2ieee(2512)=15`, `(2500)=15`, `(2532)=16`). Reviewer did not read
`soc.Mmio` definition (previously reviewed elsewhere) or the
`C6_PHY_PBUS_FORCE_STATUS_REG` definition in `phy_bringup.blood` (0x600A0910).

New file `phy_leaves.blood`:
- `c6_phy_set_txclk_en(enable)`: RMW 0x600A0910 mask 0xFFFCFFFF, set
  0x00030000 when enabled.
- `c6_phy_txbbgain_to_index(gain)`: 32->3, 128->1, 160->4, 256->2, else 0.
- `c6_phy_index_to_txbbgain(index)`: [0,128,256,32,160], else 128.
- `c6_phy_mhz2ieee(freq)`: 2484->14, <=2483 -> (freq-2407)/5,
  >2484 -> (freq-2512)/20+15, low-byte sign-extension.
- LeafMock fake Mmio and table/register tests (79 total workspace tests).

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 79
  passed, 0 failed.
