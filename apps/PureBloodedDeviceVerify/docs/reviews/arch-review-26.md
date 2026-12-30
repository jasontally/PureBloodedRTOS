# Architecture review 26: TCP self-test at boot

Reviewed with `platform/net/docs/reviews/arch-review-5.md` by fresh Claude
Haiku 5.5: `main.blood` lines 620-639 including `let tcp_ok =
net.tcp_self_test()` / `tcp=1/0` log. Verdict APPROVE WITH NOTES then APPROVE
after medium transition fix; no open issue. Log only, no control-flow change.

Image /tmp/deviceverify.bin sha256
c6ae3c89d50026974d641a0ff05e3678a4c752729538403ab304eb3f70dae641 flashed at
0x100000; 60 s port gate passed; boot self-test logs tcp=1 with existing
loopback/netlink/ipv6/lowpan/PHY/BLE checks.
