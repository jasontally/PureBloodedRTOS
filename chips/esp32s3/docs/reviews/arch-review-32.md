# Architecture review 32 — ESP32-S3 PHY wr_rf_freq_mem

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_freq.blood 1-141 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW test checked only final state, not intermediate writes. Accepted low; function writes each word in a loop with shared base/strobe path, and mock asserts on unmapped addresses. Final-state plus wrap coverage kept.
- LOW no test for index wrap. Fixed: added index=86 test (3*86=258 -> base 2, final ctrl low byte 4, data last word 0x33333333).
- INFO fidelity to libphy rests on disassembly-derived spec; hardware boot/R validated with image 6ef427f4fdb956c6e9bb6f022e32667d720875505238891ae1f4c73f53458a59.

Verified: base=(3*index)&0xff, ctrl low byte=(base+i)&0xff preserving upper bits, data 0x6000E148=words[i], strobe bit9 set then cleared each pass, fence at end. Gate: check ok, 498 passed, 0 lint findings.
