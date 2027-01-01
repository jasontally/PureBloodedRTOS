# Architecture review 66: UART Wi-Fi connect command for rate verification

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of the
uncommitted `apps/PureBloodedDeviceVerify/main.blood` diff after commit
3a24ae9: `uart_wifi_args` parsing `C <ssid> <pass>` (SSID 1..32 bytes, WPA2
passphrase 8..63 bytes, optional trailing spaces), parser kind 17 packing
ssid start/len and pass start/len, handler calling `wifi_connect_c6` with line
slices, applying `apply_wifi_connect`, printing ack wificonnect with stage,
auth/assoc/wpa2/status/tx, channel, basic_rates, rt_rate_500k, bssid, ssid,
lengths and attempts; help entry; parser tests.

Verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Low findings resolved:
- Handler now consumes `cmd.x`, `cmd.y`, and `cmd.down` (unpacked into pass
  start/len) instead of re-running `uart_wifi_args`, so the packed `down`
  field is used and parsing is not duplicated.
- Tests now also reject a 33-byte SSID and trailing junk after the passphrase.
- Control bytes are treated like the rest of the UART parser (consistency
  noted, not changed).

Checked: UART line buffer is 48 bytes; token bounds and slices are valid;
`down` packing fits u32; early returns leave state unchanged; password is
never printed; ack field order and bssid loop are correct.

Hardware evidence on final image SHA-256
`6d20666858de4cd6603ec82338877f7e3e45e243d0c5ca4a06634c5c627db0b0`:
`ack wificonnect ok=1 stage=9 auth=1 assoc=1 wpa2=1 status=0 tx=1 ch=1
basic_rates=15 rt_rate_500k=22 bssid=240:129:117:4:15:254
ssid=ATT357 ssid_len=6 attempts=3`; S3 Wi-Fi promiscuous capture during the
same connection: `C6 fc=0xb0 rate=3 len=34` (auth, 3 frames),
`C6 fc=0x00 rate=3 len=70` (assoc, 2 frames), `C6 fc=0x88 rate=3 len=159`
(EAPOL M2), `C6 fc=0x88 rate=3 len=137` (EAPOL M4); rate index 3 = 11 Mbps.
60 s reboot gate: 1977 bytes, thread_attach=1, phy_init=1 status=1
flags=26269352, no panic/WDT/backtrace. Host gate: check ok, 476 passed,
0 lint findings.

Note: connect attempts can fail transiently (scan/auth/M1 timing) and the AP
handshake succeeds on a later attempt; the command reports attempts so the
host can retry. Thread peer validation remains blocked on hardware.
