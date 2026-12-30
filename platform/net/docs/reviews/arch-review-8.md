# Architecture review 8: DHCPv6 message codec and client state machine

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `platform/net/dhcpv6.blood` and DeviceVerify boot `dhcp6` log.

Initial verdict APPROVE WITH NOTES; medium: DUID storage capped at 12 bytes
rejecting DUID-LLT 14 and DUID-UUID 18. Fix expanded ClientID/ServerID to
[32] and parse 4..32 (longer rejected ceiling), request builder takes [32] len
<=32 guard72, self-test [32], added DUID-LLT(14, type1) and DUID-UUID(18)
tests. Low fixes: nested IA_NA suboptions validated for every IA_NA; IA_ADDR
slen<24 now returns None; doc 4..32; LLT test type byte fixed. Fresh re-review
verdict APPROVE, no findings.

Verified header type+xid, TLV bounds, DUID-LL/LLT/UUID, IA_NA/IA_ADDR offsets,
ORO/preference/rapid/DNS parsing, builders solicit42/request<=70/advertise76/
reply96 with 48/64/96/128 guards, state transitions
Init->Soliciting->Requesting->Bound->Renewing->Rebinding->Bound, NoBind->Init.

Hardware evidence apps/PureBloodedDeviceVerify/docs/reviews/c6-dhcp6-evidence.txt:
image sha256 2dfabbe1d527688d41222856b980a174e4a87b7ea0f6bcc9854491fac6417081
flashed at 0x100000; 60 s gate passed; capture bytes=2402 shows loopback=1
netlink=1 ipv6=1 lowpan=1 tcp=1 dhcp=1 slaac=1 dhcp6=1, phy_init=1 ...
ble_mac_tx=1 silent=1 flac_sweep=1, no panic/WDT/backtrace.

Evidence: check/lint 0; net 18 tests passed; DeviceVerify 13 passed; root 400
passed.
