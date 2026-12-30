# Architecture review 16: RX 11b option PHY primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
First pass APPROVE WITH NOTES (wrapper lines were out of first scope; low
note tests used only all-zero/all-ones patterns; caught doubled-prefix typo
C6_C6_PHY_TXRX_OFF_SET2). Fixed typo, added mixed-pattern 0xA5A5A5A5
assertions for all six helpers. Follow-up review of wrapper, constants, and
tests returned APPROVE; re-computed all mixed-pattern expectations by hand.
Remaining low suggestion: no fake-MMIO test for wrapper call order.

Changes:
- `rf.blood`: C6_PHY_RX_11B_CFG0_REG (0x600A7044), CFG1 (0x600A7104), CFG2
  (0x600A7124), AUX (0x600A8004); pure helpers and MMIO wrapper for
  rx_11b_opt; literal and mixed-pattern tests.

Evidence:
- `blood-dev-new test --frozen`: 24/24 passed; check ok; lint 0 findings.
