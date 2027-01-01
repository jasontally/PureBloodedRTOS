# Architecture review 46 — ESP32-S3 ram_pbus_force_mode

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_pbus.blood 1-176 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW delay ordering not observed because test passes no-op delay; accepted note (callback type fn(u32)->() cannot capture mock). Upgrade path: mock-backed delay recorder when a recorder service API is available.
- LOW SYSCON gate clear path covered by top-untouched assertion; set path covered by 0xFF80ABCD -> 0x3280ABCD -> 0x3200ABCD.
- Verified debug=true masks 610C 0xF7FFFFFF and sets 6104 bit0; debug=false clears 6104 bit0, sets 610C bit27, gates top sequence on SYSCON bit1, masks/ORs correct.

Gate verified in isolated worktree at HEAD+this change due main tree unrelated uncommitted apps/QemuRiscv32Probe workspace load failure: check ok, 516 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
