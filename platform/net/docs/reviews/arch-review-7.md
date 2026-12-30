# Architecture review 7: ICMPv6 RS/RA codec and SLAAC EUI-64 generation

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `platform/net/slaac.blood` (252 lines) and DeviceVerify boot `slaac` log.

Initial verdict APPROVE WITH NOTES. Verified RS type133/code0/reserved/options/
SLLA/checksum, RA type134 header offsets (hop limit4, flags5, router lifetime6,
reachable8, retrans12), options SLLA16..24, MTU24..32 (BE at28), PIO32..64
(prefix_len34 flags35 valid36 preferred40 prefix48), first-wins/unknown skip,
EUI-64 IID prefix_len==64, self-test fields/prefix/address, buffer sizes, no
false-pass paths. Medium finding: corruption test did not isolate option
validation (no-op write + checksum failure). Fix: set SLLA option length byte
17 to 0 with recomputed valid checksum -> parse None; build second RA and set
option length 8 (extends past 64) with valid checksum -> parse None; removed
no-op. Fresh re-review APPROVE WITH NOTES, medium resolved; low note: confirm
first option at byte16 is SLLA type1 (builder writes out[16]=
NDP_OPT_SOURCE_LLADDR=1, confirmed). Low: checksum roundtrip only here but
icmpv6 fixed vector covers ipv6_upper_checksum.

Hardware evidence apps/PureBloodedDeviceVerify/docs/reviews/c6-slaac-evidence.txt:
image sha256 98a1300d5cf6c1020c6c962e415c23136519bfc3f3205d42929be1adf4107168
flashed at 0x100000; 60 s port gate passed; 15 s capture bytes=2392 shows
loopback=1 netlink=1 ipv6=1 lowpan=1 tcp=1 dhcp=1 slaac=1, phy_init=1 ...
ble_mac_tx=1 silent=1 flac_sweep=1, no panic/WDT/backtrace.

Evidence: check/lint 0; net 17 tests passed; DeviceVerify 13 passed; root 399
passed.
