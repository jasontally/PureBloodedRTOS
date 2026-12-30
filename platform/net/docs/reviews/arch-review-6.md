# Architecture review 6: DHCPv4 message codec and client state machine

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `platform/net/dhcpv4.blood` and DeviceVerify boot `dhcp` log.

Initial review CHANGES REQUESTED: HIGH offer builder guard 261 while END is
written at index 261 (needs <262); MEDIUM option 54 server id was not parsed
(siaddr only); MEDIUM tests lacked requested/server-id/flags/params/ack
chaddr/server_ip/truncation/wrong-length/boundary coverage; LOW duplicate
cookie check, duplicate Renewing+Nak arm, missing END accepted.
Fixes: offer guard <262 + exact 262 vs 261 tests; DhcpView adds
has_requested_ip/requested_ip (option50), has_server_id/server_id (option54;
server_ip remains documented siaddr), has_params/params[8]/param_len
(option55 capped 8); parser requires END; duplicate checks removed; struct
Copy removed for large_copy_struct lint. Unit tests cover discover flags
0x8000/params1,3,6/len249, request requested/server/params/len261, offer
server_id/len262/exact/one-short, ack chaddr/server_ip/server_id/router/dns/
flags0/len274, missing END, wrong option53 length, truncated TLV, bad cookie,
short/tiny. Fresh re-review APPROVE WITH NOTES; no high/medium remaining.
Low notes: option55 >8 truncation untested; header zeroes only 240 bytes
(safe via returned lengths).

Hardware evidence apps/PureBloodedDeviceVerify/docs/reviews/c6-dhcp-evidence.txt:
image sha256 9b32930131062ac8af5ac1cebcf00c5f159f814a3e19502cf7b7c66a77445373
flashed at 0x100000; 60 s port gate passed; 15 s capture bytes=2386 shows
loopback=1 netlink=1 ipv6=1 lowpan=1 tcp=1 dhcp=1, phy_init=1 ... ble_mac_tx=1
silent=1 flac_sweep=1, no panic/WDT/backtrace.

Evidence: check/lint 0; net 16 tests passed; DeviceVerify 13 passed; root 398
passed.
