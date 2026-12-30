# Architecture review 68: C6 ram_txcal_debuge_mode

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_txcal_mode.blood` against verbatim libphy `ram_txcal_debuge_mode`
disassembly plus ROM phyFuns table/override evidence (slot140
ram_pbus_xpd_tx_on; slot28 rom_en_pwdet): APPROVE WITH NOTES. Call order,
param_12 offset 0x12, DCO entry 0 selection math (idx<<3 + 0xA8),
set_txclk_en(true) arg, and en_pwdet tail call matched. Four low test notes
fixed: preload force_mode bit27, preserve force_test bit0, clarify
FORCE_STATUS comment, assert WDT54 0x9FFFFFFF. Delta APPROVE WITH NOTES (low
note only: mock set/get kind indices intentionally differ; not blocking).
Unchecked external constants/primitive bodies previously reviewed.

New file `phy_txcal_mode.blood`:
- `c6_rom_ram_txcal_debuge_mode(param_12, dco_entry0, delay_us,
  max_polls) -> bool`: pbus_debugmode; ram_pbus_xpd_tx_on(param_12, 0);
  pbus_set_dco(dco_entry0); set_txclk_en(true); rom_en_pwdet().
- `TxcalModeMock` with pbus/pwdet/wdt registers and tests (87 total).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 87
passed, 0 failed.
