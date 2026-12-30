# Architecture review 31: BLE legacy advertising RX scan backend

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`ble.blood` lines 40-152 (BleAdvView, BleScanHit, parse_ble_adv, tests) and
`main.blood` lines 60-189 and 410-449 (ble_radio_prepare refactor, put_ascii,
ble_scan_pdu hardware RX loop over channels 37/38/39, PAIR scan-only log).
Verdict APPROVE WITH NOTES, no blocker/high/medium findings.

Verified: parse_ble_adv accepts legacy types 0/1/2/4/6 and rejects scan/connect
requests 3/5 and >6; header txadd bit6; length byte and payload bounds;
ADV_DIRECT_IND payload >=12 and AD offset14 vs8; flags/name first-field copy
max31; AD bounds; tests cover own ADV_IND, synthetic ADV_NONCONN_IND, type6,
truncation, malformed AD length, 1-byte input. ble_radio_prepare preserves the
verified TX bring-up order; ble_mac_tx_adv calls prepare+write+tx. ble_scan_pdu
initializes all BleScanHit fields, max300 windows, 100-window dwell per channel,
max_polls 1M per hardware RX window, bounds plen/n/raw reads, counts statuses,
logs parse-fail raw once; found branch logs scan-only ok=1 without setting
Paired, not-found uses apply_ble_pair(false). Low notes accepted: zero-length
name AD corner (not a false pass), put_ascii bounded spin ceiling, no progress
heartbeat during scan. No connection/SMP pairing is implemented; PAIR remains a
passive scan/discovery action.

Hardware evidence `docs/reviews/c6-ble-rx-evidence.txt`: image sha256
e54f2751558b150cc1c6169a465cac7c56e09334912108915398b9b53ee85e0b flashed at
0x100000; 60 s port gate passed; PAIR scan received CRC-good over-air legacy
advertising PDUs (type2 ADV_NONCONN_IND raw 66:37:28:84:34:47:63:58:30:255:... and
type0 ADV_IND raw 96:25:121:227:70:53:195:77:2:1:26:2:10:8:12:255:...) with
good=1, timeout=299; check/lint 0; DeviceVerify 15 tests passed; root 403 passed.
