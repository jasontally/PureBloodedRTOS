# Architecture review 40 — ESP32-S3 rfpll_cap_init_cal and set_rfpll_freq

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two re-review rounds.

Files read: chips/esp32s3/phy_rfpll.blood 1-356 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

Round 1 CHANGES REQUESTED:
- MEDIUM candidate range: confirmed from libphy compare-after-increment that each round tests cap+1..cap+10 (10 candidates, cap+11 exclusive). Code already matched; doc clarified; mock reg1_writes counter and assertion 21 (would be 23 for 11) added.

Round 2 CHANGES REQUESTED:
- HIGH u32 underflow trap in descending `(start_down - candidate) & 0xffff` for low cap. Fixed to `(start_down + 0x10000 - candidate) & 0xffff`; cap=0 wrap test added asserting Some(0) and 21 reg1 writes.
- LOW comment wrap fixed.

Round 3 APPROVE WITH NOTES:
- Verified underflow fix bounds (start_down<=0xffff, sum<=0x1ffff) and hand-traced cap=0 round0 values 0,0xffff..0xfff7 / round1 1..10 / 21 writes.
- NOTE N1 sum truncation to 16 bits per step and count mask are libphy parity (extui a5,0,16 / mask 0xFF); documented in function comment; cap=0 test locks the wrap.

Gate verified in isolated worktree at HEAD+this file because main tree has unrelated uncommitted apps/QemuRiscv32Probe that fails workspace load: check ok, 510 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated init1=1).
