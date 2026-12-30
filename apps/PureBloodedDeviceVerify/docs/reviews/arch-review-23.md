# Architecture review 23: netlink self-test at boot

Reviewed with `platform/net/docs/reviews/arch-review-2.md` by fresh Claude
Haiku 5.5: `main.blood` lines 600-639 including new `net.link_self_test()` /
`netlink=1/0` boot log. Verdict APPROVE WITH NOTES, no blocker/high/medium.
No control-flow change; net package caps: [].

Hardware evidence `docs/reviews/c6-netlink-evidence.txt`: image sha256
7a471137babe4d69e34b9dc4c929afff6e1563b005fe0b0ad294e61c0a3f2b03 flashed at
0x100000; 60 s port gate passed; 15 s capture bytes=2353 shows `loopback=1`
`netlink=1`, `phy_init=1 ...`, `ble_mac_tx=1`, `silent=1`, `flac_sweep=1`,
no panic/WDT/backtrace.
