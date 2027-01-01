# Architecture review 10 — CCMP framing and AES-CCM M=8

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: platform/net/ccmp.blood 1-226; platform/net/aes_ccm.blood 110-275; platform/net/dhcpv4.blood 145-195; skill SKILL.md 1-216.

## Round 1 verdict: CHANGES REQUESTED

- HIGH ccmp.blood:116,151-154 — temp 768-byte buffer overflowed for payloads 761..768 before MIC check. Fixed: temp is 776 bytes (payload+MIC) in seal and open; added 768-byte payload test.
- MEDIUM ccmp.blood:67-70,109,145 — QoS bit and header length could disagree and read past header. Fixed: ccmp_aad requires 24 non-QoS, 26 QoS without Order, 30 QoS with Order; mismatch tests added.
- LOW ccmp.blood:137 — implicit underflow on short frame. Fixed: explicit `len < hlen + 16` guard; truncated test added.

## Round 2 verdict: APPROVE WITH NOTES

Files read: platform/net/ccmp.blood 1-271; aes_ccm.blood 110-275; dhcpv4.blood 145-195; skill 1-216. All three fixes verified.

- LOW ccmp.blood:68-69 — public ccmp_aad read header[0..1] before checking length. Fixed: guard `header.len() < 2`; one-byte test added.
- LOW ccmp.blood:270 — truncated test failed at type check, not length guard. Fixed: test now sets valid QoS+Protected FC with a 40-byte frame so the explicit length check is exercised.

No open findings. Hardware (ATT357 WPA2-PSK + DHCP over CCMP): `dhcp=1 dhcp_stage=26 dhcp_tx=2 dhcp_rx=2 ip=192.168.1.106 subnet=255.255.255.0 gw=192.168.1.1 dns=192.168.1.1 lease=43200`. Gate: check ok, 489 tests passed, 0 lint findings.
