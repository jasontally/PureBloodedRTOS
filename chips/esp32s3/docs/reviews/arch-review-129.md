# Architecture review 129 — ESP32-S3 ROM spur_cal

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_spur.blood 1-48 (full); chips/esp32s3/phy_rom_spur_tests.blood 1-10 (full).

## Verdict: APPROVE WITH NOTES

- Verified zero guard, mul16u/signed division/mull sequence, a10/a11/a8 arithmetic, threshold branch returning -a8, wrap/second branch addx/subx/addx sequence, and sign handling.
- Hand-checked test vectors: (101,2,10,9)->-10, (101,1,10,9)->1, (100,1,10,10)->0, zero a4/a5->0. Checked overflow/trap safety (max product 255*65535, nonzero divisors, wrapping ops).
- Notes accepted: expected values derive from ROM disassembly not hardware capture; optional high-bit wrap vector future coverage. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 621 passed, 0 lint findings.
