# Architecture review 31 — ESP32-S3 PHY frequency control helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_freq.blood 1-100 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW mock silently accepted unknown addresses. Fixed: read32 asserts false on unmapped address; write32 uses if/else with assert false on unmapped.
- NOTE register addresses/bit positions 0x6000E130 bit17, 0x6000E0C4 bit25 derived from libphy phy_hw_freq.o disassembly; noted for register-map confirmation when hardware path is wired.

Verified: resetn clear then set bit17 preserving unrelated bits; en clears bit25; dis sets bit25/fence/delay_us(2); test initial 1 preserves to 0x20001 and ctrl 1 -> 0x02000001 -> 1. Gate: check ok, 498 passed, 0 lint findings. S3 target hash unchanged fa8c152ca56f1ccb369c0d3b3834d19330ed86e671f01efab92ccf5859adb392.
