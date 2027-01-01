# Architecture review 79 — DeviceVerify C6 over-air net wiring and docs

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: apps/PureBloodedDeviceVerify/main.blood 442-482, 1420-1465, 2012-2058; wifi.blood 485-536; README.md 1-104; docs/network-stack-plan.md 170-195; root README.md 48-55; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- NOTE LOW main.blood:1441-1460 / 2035-2054 — GUI and UART DHCP/net logging blocks duplicate; optional shared helper, not required.
- NOTE LOW README.md:63-65 — DHCP ack sample omitted trailing net fields; fixed wording to mark it partial and point to the net-fields sentence.
- NOTE LOW WifiConnectResult Copy removed — full `blood check` confirms all call sites compile; `blood lint` now reports 0 findings.

Verified: net fields written only when `dh.ok`, logged only inside `dhcp_ok`; dns_ip printed only when `dns_ok`; defaults initialized; README ATT357 values match hardware; root README and network plan claims consistent.

No blocker or high findings. Hardware final C6 boot: `=== DEVICE VERIFY ===`, `screen=368x448`, `silent=1`, `rtc=1 ...`; connect line above. S3 release restored at 0x0: `board=s3 ... psram=1 pages=128 lp_core=1 mp3=1 pcm=46080 silent=1`, `L -> ack lp ok=1 counter=1279 us=7491`. Full gate: check ok, 492 passed, 0 lint findings.
