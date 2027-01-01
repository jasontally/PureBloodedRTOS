# Architecture review 11 — DNS A query/reply and ICMP echo codecs

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: platform/net/dns.blood full; platform/net/icmp.blood full; skill SKILL.md 1-216.

## Round 1 verdict: APPROVE WITH NOTES

- MEDIUM dns.blood:89-122 — parser matched only transaction ID, not question name. Fixed: `parse_dns_a_reply(data, id, want_name)` expands the response question name (labels and compression pointers) and compares it with the wanted wire-name; requires QTYPE A / CLASS IN; wrong-name test added.
- LOW dns.blood:14-31 — dotted name limit allowed 255-byte dotted names (257 wire bytes). Fixed: `name.len() + 2 <= 255`; added 254-byte reject test.
- LOW/INFO dns.blood:114-116 — first IN A only; documented ceiling.
- NOTE icmp.blood:84 — slice bounds rely on `parse_ipv4` guaranteeing `total_len <= data.len()`; verified in `platform/net/ipv4.blood` (parse_ipv4 rejects `data.len() < total_len`).

## Round 2 verdict: APPROVE WITH NOTES

Files read: platform/net/dns.blood 1-215; platform/net/icmp.blood 1-155; skill 1-216. Question match and name limit fixes verified.

- LOW dns.blood:147-188 — TC bit/opcode ignored; all reads bounds-checked. Accepted for verification use; else reject TC later.
- LOW icmp.blood:145-147 — test uses `net.` prefix inconsistency; style only.

No blocker or high findings. Tests: DNS 1 passed, ICMP 2 passed; hardware C6 `dnsq=1 dns_ip=104.20.23.154 ping=1` on ATT357. Full gate: check ok, 492 passed, 0 lint findings.
