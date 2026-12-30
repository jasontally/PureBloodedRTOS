# Architecture review 4: 6LoWPAN mesh/fragment/IPv6 dispatch core

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `platform/net/sixlowpan.blood` (215 lines), IPv6 UDP helpers/tests in
`udp.blood`, and DeviceVerify boot `lowpan` log.

Initial verdict APPROVE WITH NOTES. Verified RFC 4944 dispatch constants/masks
(0x41 IPv6, mesh 0xC0/0x80, FRAG1 0xF8/0xC0, FRAGN 0xF8/0xE0), 11-bit
datagram_size layout, tag BE, FRAGN offset 8-octet units, payload bounds,
mesh header V/F/hops address lengths, uncompressed IPv6 wrap/unwrap, buffers.
Medium findings fixed:
1. hops-left==15 extension byte was not handled: now documented ceiling and
   rejected in parse (==15) and build (>=15) with test.
2. 6LoWPAN self-test used IPv4 UDP checksum: added IPv6 UDP helpers
   udp_checksum_ipv6/build_udp_ipv6/parse_udp_ipv6 (mandatory nonzero checksum;
   fixed vector src 2001:db8::1 dst 2001:db8::2 ports 19788 "ping" checksum
   0x2AF8 independently computed in Python; zero checksum rejected), and
   sixlowpan self-test uses build_udp_ipv6 + parse_udp_ipv6 on IPv6 frame.
3. Low build_frag1 payload.len<=datagram_size added with test.
Fresh re-review APPROVE WITH NOTES, no blocker/high/medium remaining. Low notes
left: doc says hops >15 vs code >=15; short-frame test uses dispatch 0x00 for
1-byte slice (length guard still covered by parse_lowpan_ipv6 short?); `?? 0`
in self-test fails closed via later parse.

Hardware evidence apps/PureBloodedDeviceVerify/docs/reviews/c6-lowpan-evidence.txt:
image sha256 96f5f24bafaafd92a941f7785eef7aa9811b2482cc9050096a13c527b9cf29b8
flashed at 0x100000; 60 s port gate passed; 15 s capture bytes=2370 shows
loopback=1 netlink=1 ipv6=1 lowpan=1, phy_init=1 ... ble_mac_tx=1 silent=1
flac_sweep=1, no panic/WDT/backtrace.

Evidence: check/lint 0; net 14 tests passed; DeviceVerify 13 passed; root 396
passed.
