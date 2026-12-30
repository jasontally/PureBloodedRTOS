# Architecture review 19: DeviceVerify C6 BLE MAC integration

Two fresh Haiku 5.5 review sessions (`opencode-go/claude-haiku-5-5/low`) of
`ble.blood` 1-39, `main.blood` 1-60/69-95/300-320/550-562/604-616,
`README.md` 30-60, `package.blood` 1-17, and `package.lock` 1-100:
APPROVE WITH NOTES. No open high/medium findings.

Changes:
- `ble.blood`: `ble_adv_pdu` builds the plain legacy ADV_IND PDU (flags +
  complete local name PUREBLOOD-C6) that the C6 MAC block whitens and CRCs;
  short-buffer rejection test.
- `main.blood`: display DMA window tail split (`BLE_TX_BUF_ADDR` +0x3900,
  `BLE_RX_BUF_ADDR` +0x3A00, inside 16 KiB window; row batches end at +0x3900
  exclusive for max 448 width); `ble_delay_us`, `ble_mac_tx_adv` bring-up
  (systimer, PHY clocks, BT clock/reset, four BTBB writes, PLL 2402 MHz,
  radio init, buffer write, tx_one ch37); boot `ble_mac_tx=<0|1>`; `.BleAdv`
  logs `pdu=1 len=25 mac=<0|1> ok=0 backend=mac-event` (`missing` on MAC
  failure) and keeps screen `NO RADIO`. RF PHY front-end enable not ported,
  so no over-the-air success is claimed.
- `README.md`: BLE MAC status text updated, including `backend=missing`.
- `package.blood` / `package.lock`: pins bumped to esp32c6 `b1a689d` and BSP
  `9ccf00b`; 11 verified dependencies.

Review notes (low, resolved or accepted):
- Medium overlap question resolved: row batches end at base+0x3900 exclusive,
  TX PDU at +0x3900..+0x3919, RX at +0x3A00; width guard `w > 448` rejects
  wider panels.
- `c6_systimer_init` returns always true, so `let _ =` is harmless.
- `ble_mac_tx_adv` reruns bring-up on each ADV tap (timing note only).

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`:
  13 passed, 0 failed.
- Built target image `verify_blemac.elf/bin`, flashed at 0x100000. Boot:
  `screen=368x448`, mic/touch/silent/flac/rf/lp self-tests pass,
  `bt_bb_init=1`, `ble_mac_tx=1`.
- 60 s reboot-loop gate: bytes 2271, no panic/WDT/backtrace, port present.
  Final verification image remains deployed on /dev/cu.usbmodem3101.
