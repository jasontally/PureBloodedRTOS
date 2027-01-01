# Architecture review 77 — DeviceVerify DHCP wiring and docs

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: apps/PureBloodedDeviceVerify/main.blood 18-30, 438-462, 1418-1445, 2005-2025; README.md 1-98; docs/network-stack-plan.md 170-195; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW main.blood:447 — TK copy ptk[32..48] is bounded and correct.
- LOW main.blood:448-457 — DHCP result copied unconditionally; IP fields printed only when dhcp_ok, safe.
- LOW main.blood:2012 vs 1427 — UART line omits pass_len; logging difference, not a defect.
- NOTE docs/network-stack-plan.md:172-173 — dns= is the DHCP option, not a DNS query test. Fixed: plan now states DNS queries, netif apply, ARP/TCP/socket/HTTP over air, and net.wifi remain open.
- NOTE README.md:65-67 — WPA3 DHCP not separately recorded; accurate as written.

No open findings. Hardware C6 boot: `screen=368x448`, `silent=1`, `rtc=1 ...`; UART ATT357 connect logged DHCP success above. S3 release image restored at 0x0 and booted: `board=s3 devices=31 ...`, `psram=1 pages=128`, `lp_core=1`, `mp3=1 pcm=46080`, `silent=1`, `L -> ack lp ok=1 counter=1278 us=7529`. Gate: check ok, 489 passed, 0 lint findings.
