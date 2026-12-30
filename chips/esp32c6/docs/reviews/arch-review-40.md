# Architecture review 40: PHY frequency-switch control bits

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. `phy_freq.blood` full (1-55): APPROVE WITH NOTES. Medium: bounded busy-poll
   function had no host test. Added FreqMockMmio test for success/timeout.
   Low: reg_init test repeated impl OR expression (fixed with literals), en/dis
   identical masks needed source note (added).
2. Delta re-review (1-111 EOF): APPROVE WITH NOTES. No blocker/high/medium
   findings. Verified mask math, channel field 0x1280, success first poll,
   timeout exactly max_polls. Low comment about dis bit28 corrected, polls
   local marked mut.

Changes:
- `phy_freq.blood`: pure-Blood PHY frequency-control register helpers
  (0x600A00C0) translated from libphy phy_hw_freq.o and ROM freq_chan_en_sw:
  reg init mask, en/dis masks, channel enable stages, delay callback and
  bounded busy poll on 0x600A00CC bit8; fake-MMIO success/timeout test.
  Ceiling documented: actual RF synthesizer frequency still requires ROM
  PLL/I2C routines.

Evidence:
- `blood-dev-new test --frozen`: 49/49 passed; check ok; lint 0 findings.
- Hardware probe after c6_modem_phy_enable: ctrl_after_init=1107300992;
  set_chan_sw_start(0x25) returned sw_ok=1, ctrl unchanged, busy=256 (bit8),
  no panic.

Follow-up: reviewer low note suggested `let mut polls`; Blood rejects `mut` in
`let` bindings (parse error in commit 155fbb4). Reverted to `let polls` and
re-ran gates: 49/49 passed, check ok, lint 0. Final code matches review.
