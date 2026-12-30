# Architecture review 120: C6 ROM pbus aux (xpd_rx_off, set_rxgain)

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_pbus_aux.blood` lines 1-81 against docs/reviews/c6-pbus-aux-evidence.txt
lines 1-75 (verbatim ROM rom_pbus_xpd_rx_off / rom_pbus_set_rxgain) and
c6_phy_pbus_force_test. Verdict APPROVE WITH NOTES; no blocker/high/medium.
Low notes: param_2 explicit boundary matches ROM lbu phy_param+2 (documented);
Blood all-ok tracking stricter than ROM last-result (documented). Verified
xpd_rx_off calls (0,1,0),(1,1,0),(1,2,0); set_rxgain masks
((a0<<6)&0x1C0)|((a0>>4)&0x3F), ((a0>>12)&0x38)|((a0>>12)&7)|0x40, param_2;
test force_test final regs 0x10004 / 0x10000 and 6 writes.

New file `phy_pbus_aux.blood`:
- `c6_rom_pbus_xpd_rx_off(max_polls) -> bool`
- `c6_rom_pbus_set_rxgain(a0, param_2, max_polls) -> bool`
- PbusAuxMock and sequence test.
- Evidence docs/reviews/c6-pbus-aux-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 141
passed, 0 failed (includes next wip file).
