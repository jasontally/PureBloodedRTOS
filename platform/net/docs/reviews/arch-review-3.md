# Architecture review 3: IPv6 header, ICMPv6 echo, and NDP neighbor codec

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `platform/net/ipv6.blood` (161 lines) and `icmpv6.blood` (227 lines) and
DeviceVerify boot `ipv6` log.

Initial verdict APPROVE WITH NOTES. Verified link-local EUI-64 U/L flip,
solicited-node multicast, IPv6 40-byte header build/parse bounds and fields,
pseudo-header checksum, ICMPv6 echo request/reply parse/build and IPv4-style
next-header validation, NDP NS/NA format, reserved/flag handling, options SLLA/
TLLA bounds, self-test with 96-byte buffers for 40+32 replies; buffer guards.
Medium finding: checksum only tested via roundtrip sharing builder/verifier.
Fix: added fixed external vector test: src 2001:db8::1, dst 2001:db8::2,
ICMPv6 type128 echo request id 0x2222 seq1 payload "ping" checksum 0x2350
(computed independently in Python; reviewer hand-recomputed folded sum 0xDCAF
complement 0x2350); writes 0x2350 and verifies result 0. Also fixed low
notes: doc flags top three bits R=0x80/S=0x40/O=0x20; parser rejects TLLA in
NS and SLLA in NA; self-test checks reply type129/code0/id/seq/payload/checksum
and nav.target==dev.b. Fresh re-review verdict APPROVE, no new blocker/high/
medium; vector confirmed.

Hardware evidence apps/PureBloodedDeviceVerify/docs/reviews/c6-ipv6-evidence.txt:
image sha256 330b00271833c3786f5427d4fe5253119c6eead6d356bcdd2ea13f73fb311f16
flashed at 0x100000; 60 s port gate passed; 15 s capture bytes=2361 shows
loopback=1, netlink=1, ipv6=1, phy_init=1 status=1 flags=26269352 cal0=89
cal1=1, bt_bb_init=1, ble_mac_tx=1, silent=1, flac_sweep=1, no panic/WDT/
backtrace.

Evidence: check/lint 0; net 12 tests passed; DeviceVerify 13 passed; root
394 passed.
