# Architecture review 9: verification boot RF register probe

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: owner
constants confirmed in rf.blood at C6 latest: C6_PHY_BT_FILTER_REG =
C6_PHY_BB_BASE+0x900 (0x600A0900), C6_PHY_RFRX_SAT_CTRL_REG =
C6_PHY_TOP_BASE+0x5C (0x600A705C). Local literals intentional while
DeviceVerify pins C6 7a79f20 to match BSP; owner comment kept in sync.

Changes:
- `main.blood` boot self-test reads PHY BT filter and RFRX saturation
  registers via soc.reg_read32 and prints `rf_bt=<u64> rf_sat=<u64>`
  (read-only, silent).

Evidence:
- Host gates: test 9/9 passed; check ok; lint 0 findings.
- riscv32imac build ok; flashed C6 verify image serial:
  silent=1, flac_sweep=1, rf_bt=38339588 rf_sat=4118284288, no panic/WDT.
