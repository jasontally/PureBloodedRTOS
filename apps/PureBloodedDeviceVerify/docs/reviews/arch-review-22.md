# Architecture review 22: loopback network self-test at boot

Reviewed with `platform/net/docs/reviews/arch-review-1.md` by fresh Claude
Haiku 5.5: `main.blood` lines 1-738 including new boot line
`let loop_ok = net.loopback_self_test()` and `loopback=1/0` log, plus
`package.blood` net dependency. Verdict APPROVE WITH NOTES, no blocker/high/medium.
`loop_ok` only logs, does not alter boot control flow; net package caps: [].
Low notes fixed in net loopback test; remaining low: test only covers MF, n bound
documented in net review.

Hardware evidence `docs/reviews/c6-loopback-evidence.txt`: image sha256
2ca8e30089a9e058174ec30a3dbb039f751a87460509cddff69326dcfbd2828b flashed at
0x100000 on /dev/cu.usbmodem3101; 60 s port gate passed; 15 s serial capture
bytes=2341 shows one banner, `loopback=1`, `phy_init=1 status=1
flags=26269352 cal0=89 cal1=1`, `bt_bb_init=1`, `ble_mac_tx=1`, `silent=1`,
`flac_sweep=1`, `lp_core=1`, no panic/WDT/backtrace.
