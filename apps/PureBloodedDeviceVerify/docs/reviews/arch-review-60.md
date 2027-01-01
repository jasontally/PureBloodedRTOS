# Architecture review 60: C6 shared-radio coexistence backend

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`chips/esp32c6/coex.blood` (new) and TX-power helpers in
`chips/esp32c6/ble.blood` and `chips/esp32c6/ieee802154.blood`: RadioOwner
Wi-Fi/BLE/IEEE802.15.4 slot mapping, `C6RadioCoex` state, stop old radio
MAC/RX, enter selected protocol shared clocks/baseband, apply BLE/ZB stored TX
power, delegate Wi-Fi TX power to `c6_phy_set_wifi_tx_power`, hardware
switch/stop/failure counters, pure slot/default tests, and runtime set/get
register helpers (BLE BTMAC+0x50C 0..15, ZB TX_POWER 0..31).

Final verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Low findings resolved:
- Moved the `c6_ble_tx_one` doc block back above `c6_ble_tx_one` and kept the
  new `c6_ble_set_tx_power` doc separate.
- `c6_ble_get_tx_power` now masks with 0x0F matching the validated range.
- `c6_coex_set_wifi_tx_power` doc now explicitly delegates 1..21 dBm
  validation to `c6_phy_set_wifi_tx_power`.
- Removed the unused `wifi_tx_dbm` duplicate field from `C6RadioCoex`;
  Wi-Fi power lives in PhyParam as the single owner.
- Noted that the pure test covers mappings/request/release; hardware `X`
  covers switching/stop/enter with `hw_fail=0`.

Hardware evidence (final image SHA-256
`03d156e931e6a30ac52bd66833fa01b1f712e88923354da78df2cb26e06d11b3`):
`ack coex ok=1 slices=24 wifi_ok=2 ble_ok=15 zb_ok=7 sched_sw=5 preempt=4
hw_sw=5 hw_stops=4 hw_fail=0 us=44492`; 60 s reboot gate clean.
