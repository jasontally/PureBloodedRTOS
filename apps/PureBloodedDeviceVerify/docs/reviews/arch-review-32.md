# Architecture review 32: BLE CONNECT_IND and SMP pairing PDU codecs

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed new
`ble_ll.blood` (215 lines) and the DeviceVerify boot `ble_ll` log. Initial
verdict APPROVE WITH NOTES; medium F1: doc claimed interval 6..11 rejected
while code only rejected outside 6..3200. Fixed doc to state 6..3200 and note
channel-map upper reserved bits/hop range unchecked. Low F3 added reject tests
for wrong length, truncation, zero access address, zero CRCInit, timeout 9,
empty channel map, SMP oob>1, maxkey<7, key-distribution high bits. Fresh
re-review verdict APPROVE WITH NOTES: F1/F3 fixed, no blocker/high/medium;
remaining low notes: a restore-only chmap setup line is dead setup, and doc
could mention timeout 10..3200 next to interval. Verified CONNECT_IND offsets
(type5, len34, InitA/AdvA, LE AA/CRCInit, window/interval/latency/timeout,
chmap, hop/sca), SMP Pairing Request/Response fields and Confirm/Random copy.

Hardware verification pending: build `/tmp/deviceverify.bin` sha256
4dccb17f8574682d6f7c49cee5c0262547f964af53de0c6afab11a375759e62a was not
flashed because the device vanished from USB (`/dev/cu.usbmodem3101` missing,
esptool failed to connect). No boot `ble_ll=1` hardware evidence yet.
Check/lint 0; DeviceVerify 16 tests passed; root tests passed.
