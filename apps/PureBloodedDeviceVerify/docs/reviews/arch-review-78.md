# Architecture review 78 — C6 over-air netif/ARP/ICMP/DNS/TCP checks

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: apps/PureBloodedDeviceVerify/c6_net.blood full (437 lines); c6_dhcp.blood 1-45, 100-125, 170-320; wifi.blood 485-536; skill SKILL.md 1-216.

## Round 1

One review was INCOMPLETE at line 220 (cut inside `ping_probe`). Findings from the read ranges:

- MEDIUM c6_net.blood:142 — wait_payload_until advanced RX PN/count for frames too large for the caller buffer, then dropped them. Fixed: update PN/count/copy only when `d.pn > state[1] && d.payload_len <= out.len()`.
- LOW c6_net.blood:103 — sequence masking question; verified `c6_tods_qos_header` masks `(seq & 0x0FFF) << 4`.
- LOW c6_net.blood:238-437 — dns_probe/tcp_probe lack host unit tests; recorded ceiling, hardware run validates both (`dnsq=1 tcp=1`). First-A-only and handshake-only ceilings documented.

## Round 2 verdict: APPROVE WITH NOTES

Files read: c6_net.blood 1-435 (full); c6_dhcp.blood 100-125; skill 1-216.

- LOW c6_net.blood:97-100 etc. — multiple `;` statements on one line; style only, check passes.
- LOW c6_net.blood:216-218 — ping checks id, seq, payload length, and marker bytes 0/5 rather than all 8 bytes; accepted with id/seq match.

Verified: wait PN/count fix; send buffer sizes; c6_tods_qos_header 12-bit sequence; DNS id/name/question match and UDP end check; TCP checksum before parse and SYN-ACK ack match; netif mask/route helper test; RX start/stop balance.

No blocker or high findings. Hardware ATT357 WPA2 final:
`ack wificonnect ok=1 backend=c6-wpa2-psk stage=9 auth=1 assoc=1 wpa2=1 status=0 tx=1 ch=1 basic_rates=15 rt_rate_500k=22 psk=1 sae=0 mfpc=0 mfpr=0 bssid=240:129:117:4:15:254 ssid=ATT357 ssid_len=6 dhcp=1 dhcp_stage=26 dhcp_tx=2 dhcp_rx=3 ip=192.168.1.106 subnet=255.255.255.0 gw=192.168.1.1 dns=192.168.1.1 lease=43200 netif=1 prefix=24 arp=1 ping=1 dnsq=1 dns_ip=104.20.23.154 tcp=1 net_tx=5 net_rx=4 attempts=1`
Image SHA-256 f3f15b201f04cca001151bb3a740144da64872be2d973ed1868075e0a4be3f65. Full gate: check ok, 492 passed, 0 lint findings.
