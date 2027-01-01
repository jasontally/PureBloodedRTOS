# Architecture review 61: runtime Wi-Fi TX power and DeviceVerify commands

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`chips/esp32c6/phy_most_tpw.blood` (`WifiTxPowerResult`,
`c6_phy_set_wifi_tx_power`: 1..21 dBm -> PHY+6 pp6 = dBm*4, regenerate/write
Wi-Fi TX gain table, carry pp6 in PhyParam) and
`apps/PureBloodedDeviceVerify/main.blood` (`X` coexistence time-slice command,
`Y` runtime TX-power command, `coex_slot_work`, `ble_radio_prepare_power`,
parser kinds 11/12, mut `phy`/`coex` state plumbing, parser tests).

Final verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Low findings resolved:
- Ble helper doc placement and getter mask fixed (also in review 60).
- Removed unused `wifi_tx_dbm` duplicate state; Wi-Fi power is carried only in
  PhyParam after `c6_phy_set_wifi_tx_power`.
- `coex_slot_work` BLE re-initializes modem/baseband per slice; accepted for
  the verification self-test, noted as wasteful if this path becomes a real
  long-lived scheduler.
- Wi-Fi slot returns false before `c6_wifi_rx_start` when `c6_wifi_mac_init`
  fails, so there is no started RX ring left behind; next switch also stops
  the radio.

Bounds checked: Wi-Fi 1..21 dBm, BLE <=0x0F, ZB <=31; invalid values fail
without hardware writes. X loop bounded (24 slices, guard 96); Y readbacks
match hardware.

Hardware evidence (final image SHA-256
`03d156e931e6a30ac52bd66833fa01b1f712e88923354da78df2cb26e06d11b3`):
`ack txpwr ok=1 wifi_lo_ok=1 wifi_lo_pp6=20 wifi_lo_gain=31 wifi_hi_ok=1
wifi_hi_pp6=80 wifi_hi_gain=63 ble_lo=1 ble_hi=1 zb_lo=1 zb_hi=1 us=704`;
`ack coex ok=1 slices=24 wifi_ok=2 ble_ok=15 zb_ok=7 sched_sw=5 preempt=4
hw_sw=5 hw_stops=4 hw_fail=0 us=44492`; 60 s reboot gate clean (1967 bytes,
phy_init=1 status=1 flags=26269352, no panic/WDT/backtrace).

Host gate: check ok, 474 passed, 0 lint findings with
`/tmp/blood-dev-v29-final` + `/tmp/stdstore-v29-final`.
