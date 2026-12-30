# Architecture review 15: PHY tone stop and RX gain primitives

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. Medium finding caught a real mask bug: the disassembly's
`lui a4,0xfffc0; addi -1` is 0xFFFBFFFF (clears bit 18), not 0xFFF7FFFF.
Fixed phy_stop_tx_tone_value and its test to 0xFFFBFFFF. Low note: wrapper
write order cfg1(0x420) -> cfg2(0x424) -> cfg0(0x414) matches disassembly.

Changes:
- `rf.blood`: C6_PHY_TONE_CFG0/1/2_REG (0x600A0414/420/424) and
  C6_PHY_RX_GAIN_REG (0x600A702C); pure helpers and MMIO wrappers for
  ram_stop_tx_tone and phy_force_rx_gain; literal tests.

Evidence:
- `blood-dev-new test --frozen`: 23/23 passed; check ok; lint 0 findings.
