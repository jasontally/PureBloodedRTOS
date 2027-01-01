# Architecture review 59 — ESP32-S3 ram_check_noise_floor, txiq_set_reg, rxiq_set_reg

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two chunks + fix re-review.

Files read: chips/esp32s3/phy_reg.blood 1-880 (chunks 1-450, 451-880); fix re-review lines 343-420 and 837-885; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- Chunk A: APPROVE WITH NOTES. Verified C018 bit sequence, noisefloor raw/clamp/timeout logic, txiq sign-extension/limits/masks/return, rxiq rounding/masks/returns. MEDIUM finding: while-true poll loop could hang if timer stalls. Fixed by adding max_iters: u64 backstop; LOW doc corrected to say bit24 is in C018 while timer bounds wait; added 0x80/0xFF IQ edge tests.
- Chunk B: APPROVE WITH NOTES. Verified 3 new mock registers (83 array), edge expectations and register encodings; LOW note on timer-reset phrasing (test is a nonzero-timer path, no behavior defect).
- Fix re-review: APPROVE WITH NOTES. Verified loop terminates within max_iters+1 iterations, arithmetic and new edge expectations. LOW: add test reaching max_iters/timer timeout path; added tests with bit24 clear and max_iters=3 (returns 352) and timer 10001 (returns 352). No blocker/high findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 529 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
