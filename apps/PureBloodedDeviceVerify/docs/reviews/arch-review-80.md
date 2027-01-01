# Architecture review 80 — C6 TCP HTTP/1.0 GET over air

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

## Probe review
Files read: apps/PureBloodedDeviceVerify/c6_net.blood 1-40, 285-420, 468-485; skill SKILL.md 1-200.

Verdict: APPROVE WITH NOTES.

- LOW c6_net.blood:387-390 — payload read lacked explicit `ds + payload_len <= end` bound. Fixed: added bound check before status-line bytes.
- LOW c6_net.blood:386 — data segment accepted without checking server ACK of our 18-byte request. Fixed: require `t.ack == also_seq` (seq+1+18).
- NOTE first-segment-only status-line check is the documented ceiling; sub-5-byte first segment is a false negative, not false positive.
- Verified: 18-byte GET request sequence/ACK numbers, RST acknowledges payload, TCP checksum verified before parse, bounded wait, failure paths return `(tcp_ok, false)`, stage 40/37/36 mapping.

## Wiring/docs review
Files read: main.blood 456-478, 1448-1463, 2043-2058; wifi.blood 488-537; README.md full; docs/network-stack-plan.md 170-195; skill SKILL.md 1-216.

Verdict: APPROVE WITH NOTES. `http_ok` initialized/copied/logged in both GUI and UART; README and plan claims match hardware. No blocker/high/medium findings.

Final hardware ATT357 WPA2:
`ack wificonnect ok=1 backend=c6-wpa2-psk stage=9 auth=1 assoc=1 wpa2=1 status=0 tx=1 ch=1 basic_rates=15 rt_rate_500k=22 psk=1 sae=0 mfpc=0 mfpr=0 bssid=240:129:117:4:15:254 ssid=ATT357 ssid_len=6 dhcp=1 dhcp_stage=26 dhcp_tx=2 dhcp_rx=2 ip=192.168.1.106 subnet=255.255.255.0 gw=192.168.1.1 dns=192.168.1.1 lease=43200 netif=1 prefix=24 arp=1 ping=1 dnsq=1 dns_ip=172.66.147.243 tcp=1 http=1 net_tx=7 net_rx=6 attempts=1`
Image SHA-256 d5ec0b128d6fc24f858bf01bc5b40329732a23b5bf009f4d27ec4b2b33127d39. Gate: check ok, 492 passed, 0 lint findings.
