# Architecture review 15 — ESP32-S3 MAC derivation helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/efuse.blood 1-73 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW efuse.blood:26 — two statements on one line. Fixed: split into two lines.
- NIT efuse.blood:14-15 — consecutive blank lines. Fixed.
- NIT efuse.blood:42 — type-qualified Option None matches the rest of the file/compiler expectation; left as-is.

Verified: STA+0/AP+1/BT+2/ETH+3 offsets add to last octet with 8-bit wrap matching IDF generate_mac; multicast bit check; network-order decode; tests cover vector, offsets, and wrap. Gate: check ok, 494 tests passed, 0 lint findings.
