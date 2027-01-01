# Architecture review 62: over-air coexistence and BLE TX-power commands

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of the
uncommitted `apps/PureBloodedDeviceVerify/main.blood` diff after commit
3d87826: `CoexWork`, frame counting in `coex_slot_work` (10 ms settle +
300 ms Wi-Fi RX dwell), X requiring real Wi-Fi RX frames plus BLE/ZB TX
success and zero hardware failures, new `Q` (`blepwr`) BLE burst command
(8 ADV_IND at level 0, 600 ms gap, 8 at level 13), parser/help updates.

Verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Notes:
- `Q` leaves BLE TX at level 13; every later BLE use calls
  `ble_radio_prepare_power` first, so this is safe today.
- 600 ms delay did not trip the watchdog in hardware runs.
- `c6_wifi_rx_poll` returns length only for valid frames, so frame counting
  is accurate.
Reviewed: types, parser trailing-space rule, help entry, and bounded X loop
(24 slices / guard 96) all correct.

Hardware evidence (final image SHA-256
`c6ead4c803611ae4c2dbdc102055014143181ac62a2e837446ffb3b70cc4a826`):
`ack blepwr ok=1 low_tx=8 high_tx=8 us=686420`; S3 BLE scanner saw low-power
C6 ads at RSSI -75 dBm and high-power at -49 dBm (26 dB delta).
`ack coex ok=1 slices=24 wifi_ok=2 wifi_frames=79 ble_ok=15 ble_tx=15
zb_ok=7 zb_tx=7 sched_sw=14 preempt=11 hw_sw=14 hw_stops=13 hw_fail=0
us=634878`; S3 scanner saw 6 C6 BLE ads during the same X run.
60 s reboot gate: 1963 bytes, thread_attach=1, phy_init=1 status=1
flags=26269352, no panic/WDT/backtrace.

Host gate: check ok, 474 passed, 0 lint findings with
`/tmp/blood-dev-v29-final` + `/tmp/stdstore-v29-final`.
