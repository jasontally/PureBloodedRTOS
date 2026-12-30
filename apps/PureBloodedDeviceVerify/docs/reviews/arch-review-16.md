# Architecture review 16: BLE advertising PDU builder

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. Change (`ble.blood`, `.BleAdv` dispatch, README): APPROVE WITH NOTES. No
   blocker/high/medium findings. Low notes: duplicate 25-byte PDU table in
   raw; README omitted b0 log. Both fixed.
2. Delta re-review (`ble.blood` 29-58, README 34-40): APPROVE WITH NOTES. No
   blocker/high/medium findings. Single PDU literal, copy loop, CRC append,
   length arithmetic (2+6+3+14 = 25, length byte 0x17 = 23) checked.

Changes:
- `ble.blood`: pure-Blood legacy BLE ADV_IND PDU builder (public AdvA
  C6:00:00:00:00:06, flags 02 01 06, complete local name PUREBLOOD-C6),
  CRC-24 (poly 0x00065B, init 0x555555, LSB-first over 25 bytes, appended
  MSB-first), channel 37/38/39 whitening (LFSR channel|0x40, x^7+x^4+1).
  Reference-vector test: ch37 crc=0x1F5, first whitened bytes A1 35 6E 08,
  last bytes 3E 2A 83 7F; invalid channel returns 0.
- `main.blood`: `.BleAdv` builds channel-37 packet and logs
  `ble adv pdu=1 len=28 crc=<crc> b0=<byte> ok=0 backend=missing`; still
  reports backend missing (does not fake radio success).
- `README.md`: document BLE ADV frame prep.

Evidence:
- Host gates: test 12/12 passed; check ok; lint 0 findings.
- Hardware final image: UART open BLE + ADV produced
  `ble adv pdu=1 len=28 crc=501 b0=161 ok=0 backend=missing`; boot all
  self-tests ok (flac_sweep=1 lp_core=1 bt_bb_init=1).
- 60 s gate: bytes=2340 panic=0 port_present=True.
