# Architecture review 2: Ethernet, ARP, ICMP echo, and link self-test

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
new `platform/net/{ethernet,arp,icmp,link}.blood`, `IPV4_PROTO_ICMP=1` in
`ipv4.blood`, and DeviceVerify boot `netlink` log. Verdict APPROVE WITH NOTES;
no blocker/high/medium.

Verified: Ethernet 14-byte header parse/build bounds, MAC/type/payload offsets;
ARP 28-byte Ethernet/IPv4 format validation, request/reply op, sha/spa/tha/tpa
offsets, reply Ethernet unicast and ARP field swap, wrong IP None; ICMP echo
type8/code0/checksum parse, reply builder type0/code0/id/seq/payload/checksum,
IPv4 wrap dst/proto/non-fragment checks, reply IPv4 src/dst swap and ICMP
checksum; link_self_test ARP+ICMP path; tests zero ICMP checksum before
recomputing type8 request checksum after mutating a reply packet.
Low notes: link_self_test does not assert reply Ethernet dst==mac_dev or ARP
spa explicitly (codec tests do); icmp slice bounds safe via parse_ipv4;
ipv4_write_header body not re-read this session (reviewed in arch-review-1).

Hardware evidence in apps/PureBloodedDeviceVerify/docs/reviews/c6-netlink-evidence.txt:
image sha256 7a471137babe4d69e34b9dc4c929afff6e1563b005fe0b0ad294e61c0a3f2b03
flashed at 0x100000; 60 s port gate passed; 15 s capture bytes=2353 shows one
banner, loopback=1, netlink=1, phy_init=1 status=1 flags=26269352 cal0=89
cal1=1, bt_bb_init=1, ble_mac_tx=1, silent=1, flac_sweep=1, no panic/WDT/
backtrace.

Evidence: check/lint 0; net 9 tests passed; DeviceVerify 13 tests passed; root
391 passed.
