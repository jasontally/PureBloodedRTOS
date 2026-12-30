# Architecture review 38: LP fast-mux two-step update

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low note: add explicit
fence after mux update before LP SRAM copy (added in both load/start); update
bit self-clear validated by hardware probe and cleared on next load.

Changes:
- `lp_core.blood`: LP_AON LPBUS fast_mem_mux_sel (bit31) is written first with
  update bit30 clear, then applied in a second write with bit30 set; same
  two-step disable in lp_core_start; reg_fence after each mux update.

Evidence:
- `blood-dev-new test --frozen`: 46/46 passed; check ok; lint 0 findings.
- Scratch hardware probe with two-step mux writes reloaded LP SRAM and
  restarted LP core after prior start/HP reset: marker=0xC6C0B007, counter=686.
