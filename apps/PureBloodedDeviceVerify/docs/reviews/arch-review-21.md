# Architecture review 21: BLE ADV success reflected in verification UI

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`main.blood` lines 325-350 (`.BleAdv` dispatch) against `verify.blood` lines
525-540 (`apply_ble_advertise`) and `ble.blood` lines 1-39. Verdict APPROVE
WITH NOTES; no blocker/high/medium.

Verified: `.BleAdv` passes `mac_ok` from `ble_mac_tx_adv()` to
`apply_ble_advertise`, setting Advertising on true and NoRadio on false and
marking dirty; log text matches boolean on both paths (`ok=1 backend=mac-adv`
or `ok=0 backend=missing`); PDU length 25 = header/len + AdvA 6 + flags 3 +
name 14 (0x0D type+12 chars); no fake success. Low notes: `backend=missing`
on failed attempt could read as absent backend; `mac=` and `ok=` print same
value (redundant, left unchanged).

Hardware over-air evidence: host macOS CoreBluetooth scanner (Swift
CBCentralManager, 14 s scan with duplicates) observed `PUREBLOOD-C6` advertising
at RSSI -45/-44 after UART tapped BLE tile then ADV 30 times; device UART logged
30x `ble adv pdu=1 len=25 mac=1 ok=1 backend=mac-adv`. Final image
`/tmp/deviceverify.bin` sha256
fd5424b507b1ed4869f4c8263d97c8f00934cbc817c0bf16883ffffb7119ca79 flashed at
0x100000, 60 s reboot gate passed, 15 s capture shows one boot banner,
phy_init=1 status=1 flags=26269352 cal0=89 cal1=1, bt_bb_init=1, ble_mac_tx=1,
silent=1, flac_sweep=1, no panic/WDT/backtrace.

Changes:
- `apps/PureBloodedDeviceVerify/main.blood`: `.BleAdv` applies `mac_ok` and logs
  `ok=1 backend=mac-adv` / `ok=0 backend=missing`.
- `apps/PureBloodedDeviceVerify/docs/reviews/c6-ble-overair-evidence.txt`.

Evidence: check apps/PureBloodedDeviceVerify ok; lint 0 findings; tests 13
passed; root check/lint/test pass.
