# Architecture review 17: Wi-Fi probe-request frame builder

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. Change (`wifi.blood`, `.WifiScan` dispatch, README): APPROVE WITH NOTES. No
   blocker/high/medium findings. Low notes: unused WIFI_PROBE_HEADER_LEN
   constant; 0 return sentinel ambiguous against valid CRC 0. Fixed by removing
   constant and documenting fixed frame CRC is nonzero for channels 1..13
   (host checked ch1..13 values none are 0).
2. Delta re-review (`wifi.blood` 1-32): APPROVE WITH NOTES. No
   blocker/high/medium findings. Confirmed constant removal, guard, doc; note
   that per-channel nonzero claim comes from host check, not re-derived in
   chunk.

Changes:
- `wifi.blood`: broadcast 802.11 2.4 GHz probe request (wildcard SSID, 8 basic
  rates, DS channel 1..13), IEEE 802.3 CRC-32 FCS appended little-endian,
  43-byte packet. Reference channel 6 crc=0x6F6E879A, FCS 9A 87 6E 6F; invalid
  channel returns 0.
- `main.blood`: `.WifiScan` builds channel-6 probe request and logs
  `wifi scan pdu=1 len=43 ch=6 crc=<crc> ok=0 backend=missing scans=...`;
  still reports backend missing (no fake success).
- `README.md`: document Wi-Fi scan frame preparation.

Evidence:
- Host gates: test 13/13 passed; check ok; lint 0 findings.
- Hardware final image: UART open Wi-Fi + SCAN logged
  `wifi scan pdu=1 len=43 ch=6 crc=1869514650 ok=0 backend=missing scans=1`
  (1869514650 == 0x6F6E879A); boot self-tests ok (flac_sweep=1 lp_core=1
  bt_bb_init=1).
- 60 s gate: bytes=2208 panic=0 port_present=True status_ack=True.
