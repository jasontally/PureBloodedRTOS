# Architecture review 35 — ESP32-S3 PHY wait_freq_set_busy and pll_cap_mem_update

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_freq.blood 1-283 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW sign-extension branch untested. Fixed: src=0, delta=0x8000 test expects 0xFFF80000.
- LOW doc wording about bit12 update imprecise. Fixed: comment now says shifted high byte bit0 lands at result bit12 over 0xEF00-preserved source bits.
- LOW elapsed-check ordering undocumented. Fixed: doc states elapsed check runs after poll increment without re-sampling busy bit, matching libphy; true only when a poll sees bit31 clear.
- Verified hand-traced pllcap cases (0x12ff+1->0x2200, 0x1234+0->0x1234, 0x8001+0->0x8001), 85 strobe/data writes, final ctrl low byte 0xFC, wait ready/busy/max_polls/elapsed paths, wrapping timer subtract, 0xEF00 mask.

Gate: check ok, 507 passed, 0 lint findings. S3 target image hash unchanged 6ef427f4fdb956c6e9bb6f022e32667d720875505238891ae1f4c73f53458a59 (unused by app).
