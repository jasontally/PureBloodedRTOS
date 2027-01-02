# Architecture review 130 — ESP32-S3 ROM spur one-tone writer

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rom_spur.blood 49-156 (initial full) and 1-16, 68-82, 145-159 (re-review); chips/esp32s3/phy_rom_spur_tests.blood 1-95 (full).

## Verdict: APPROVE WITH NOTES (after MEDIUM resolution)

- Initial review hand-checked table rows, word1/word2 packing, field masks, tone1 shift result, invalid-index zeroing, and reg1 writes. Raised MEDIUM that shift=(tone*7)&31 wraps for tone>=5.
- Resolution: ROM uses Xtensa SSL low 5 bits, so &31 mirrors hardware; doc and inline comment now state the hardware wrap and small-tone caller range. Re-review confirmed the source/doc match and helper 32-bit conversions. Re-review also noted shift 28..31 truncates the field in u32 exactly as hardware does; low notes only. No blocker/high/medium findings remain.

Gate verified in isolated worktree: check ok, 622 passed, 0 lint findings.
