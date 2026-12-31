# Architecture review 147: pure-Blood C6 Wi-Fi TX slot 0 and MAC init

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`chips/esp32c6/wifi.blood` TX slot 0 and MAC bring-up, and main.blood Wi-Fi
scan/connect state machine lines 70-210.

Verdict: APPROVE WITH NOTES. No blocker/high findings.

Notes and resolutions:
- Medium (no unit test for c6_wifi_tx / c6_wifi_mac_init): added `WifiTxMock`
  fake Mmio tests covering TX descriptor/buffer/length/TX_DONE and MAC init mask
  sequence; host test count now 427.
- Low (MAC init called twice in connect): removed duplicate enable/init from
  `wifi_connect_c6`; `wifi_scan_c6_match` owns the single PHY enable + MAC init.
- Low (0x407C doc did not name 31:28 mask): doc now states clears bits 31:28.
- Low (locals a..j): renamed to register-based names (`r40d8` .. `r407c3`).
- Low (stage 0 ambiguity): unsupported creds now stage 10; scan_match owns init.
- Note (PHY stays enabled after failure): accepted single-use verify flow.
- Info (BSSID printed decimal): kept existing log format for regression evidence.

Hardware evidence: image `ffc2a72553cbeaf545fa4e0000819c00f8be5014bbd977f159823734ec9f6558`;
60 s gate passed; boot capture bytes=2020 green no panic/WDT/backtrace; C6 log
`wifi connect ok=1 backend=c6-open stage=9 auth=1 assoc=1 tx=1 ch=1
bssid=132:199:187:96:42:57 ssid=aaa ssid_len=3 pass_len=0 tries=1`; temporary
S3 AP logged auth len=34 fc0=b0 rssi=-26, assoc len=43 fc0=00 rssi=-27, and
`station: c6:00:00:00:00:06 join, AID=1`.
