# Architecture review 76 — C6 DHCPv4 over CCMP

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: apps/PureBloodedDeviceVerify/c6_dhcp.blood 1-290 (round 1) and 1-312 (round 2); wifi.blood 485-525; platform/net/ccmp.blood 1-120; skill SKILL.md 1-216.

## Round 1 verdict: APPROVE WITH NOTES

- LOW c6_dhcp.blood:203,235 — wait_reply did not filter by reply type; duplicate OFFER could consume an ACK try. Fixed: want_type parameter, callers pass DHCP_MSG_OFFER / DHCP_MSG_ACK.
- LOW c6_dhcp.blood:260-290 — host test lacked CCMP seal/open roundtrip. Fixed: protected DHCPDISCOVER roundtrip test asserts PN, payload_len, and every byte.
- INFO c6_dhcp.blood:121-124 — unnamed 16 MHz tick constant. Fixed: C6_SYSTIMER_TICKS_PER_US.

## Round 2 verdict: APPROVE

- Reply type filter, CCMP roundtrip test, and named tick constant verified. No findings. Scope note: reviewer did not read net package definitions; call sites checked.

Hardware on C6 against ATT357 WPA2-PSK:
`ack wificonnect ok=1 backend=c6-wpa2-psk stage=9 auth=1 assoc=1 wpa2=1 status=0 tx=1 ch=1 basic_rates=15 rt_rate_500k=22 psk=1 sae=0 mfpc=0 mfpr=0 bssid=240:129:117:4:15:254 ssid=ATT357 ssid_len=6 dhcp=1 dhcp_stage=26 dhcp_tx=2 dhcp_rx=2 ip=192.168.1.106 subnet=255.255.255.0 gw=192.168.1.1 dns=192.168.1.1 lease=43200 attempts=1`
Image SHA-256 c8e9e7ac9bc709c541c470b2a55841e617cb6434a62a24da0a3f9d84ea20ff6d. Gate: check ok, 489 passed, 0 lint findings.
