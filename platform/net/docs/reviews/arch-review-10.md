# Architecture review 10: netif configuration and route selection state

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed new
`platform/net/netif.blood` (164 lines): Netif struct (mac, link_up, mtu,
ipv4/prefix/gateway/has_ipv4, ipv6/prefix/has_ipv6, rx_frames, tx_frames,
rx_dropped, tx_dropped), link-local EUI-64 init, DHCPv4/SLAAC apply functions,
v4 subnet/next-hop and v6 next-hop selection, MTU frame counters, test.

Initial verdict APPROVE WITH NOTES: Medium TX drops incremented rx_dropped and
no tx_dropped field; Low doc mismatches. Fixes: added tx_dropped field/init and
TX drop increment, test asserts tx_dropped1/rx_dropped0; docs corrected
(prefix 1..32, SLAAC rejects ff00::/8, v6 next-hop None for off-link/multicast/
no address). Fresh re-review verdict APPROVE WITH NOTES, no blocker/high/medium;
reviewer's local check failed on unrelated files because it invoked installed
0.0.26 compiler rather than the fork used for author validation; low notes:
mask shift conversion valid (rem1..7), plain let Copy reassignment accepted by
fork/0.0.26.

Verified EUI-64 for mac 02:00:00:00:00:01 -> IID 00:00:00:ff:fe:00:00:01,
mask bits 1/24/32 no overflow, /64 prefix byte compare, counters test.
Validation with fork toolchain: check ok, lint0, platform/net 21 passed, root
416 passed. Target image unchanged c58401c7... (netif unused/stripped; no
reflash).
