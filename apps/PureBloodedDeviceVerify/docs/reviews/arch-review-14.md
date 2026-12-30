# Architecture review 14: verification boot BT baseband init and LP retry

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: LP marker
wait result intentionally discarded because recheck catches failure; raw
BB readback addresses 0x600A2008/0x600A2018 in main (owner constants could be
promoted later, existing rf probe literals same pattern); retry loop bounded
and accepted. Pins/README match.

Changes:
- `main.blood`: `lp_core_check` retries once by reloading/restarting LP core
  when marker missing or counter stalled (handles halted LP core with stale
  marker). Boot runs `c6_modem_phy_enable` + `c6_bt_bb_v2_init` and prints
  `bt_bb_init=1/0 bb2008=<u32> bb2018=<u32>` from live readbacks; LP check
  stays before modem/BT init.
- `package.blood`/lock: BSP 132520ee90ec22b5cb424eb6a46c640680d360ea, ESP32-C6
  b020df34ac12e2be7b18d02e393895fb11a26883.
- `README.md`: document radio bring-up self-test and remaining MAC gap.

Evidence:
- Host gates: test 11/11 passed; check ok; lint 0 findings.
- Final C6 image boot: lp_core=1 lp_counter advancing (42501683 in 60 s run),
  bt_bb_init=1 bb2008=234881024 bb2018=370157578.
- UART L after BT init: ack lp ok=1 counter=42748854 us=8.
- 60 s gate: bytes=2207 panic=0 port_present=True ack_lp=True.
