# Architecture review 24: IPv6/ICMPv6/NDP self-test at boot

Reviewed with `platform/net/docs/reviews/arch-review-3.md` by fresh Claude
Haiku 5.5: `main.blood` lines 618-633 including `let ipv6_ok =
net.ipv6_self_test()` and `ipv6=1/0` log. Verdict APPROVE WITH NOTES then
APPROVE after vector fix; no open findings. Log only, no control-flow change.

Hardware evidence `docs/reviews/c6-ipv6-evidence.txt`: image sha256
330b00271833c3786f5427d4fe5253119c6eead6d356bcdd2ea13f73fb311f16 flashed at
0x100000; 60 s port gate passed; capture shows `loopback=1 netlink=1 ipv6=1`,
`phy_init=1 ...`, `ble_mac_tx=1`, `silent=1`, no panic/WDT/backtrace.
