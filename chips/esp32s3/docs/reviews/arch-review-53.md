# Architecture review 53 — ESP32-S3 wifi AGC, close_pa, fft, rx sense, tx state helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_reg.blood 1-258 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW no tests for value above 3 (tx) or above 0x1FF (rx); masks discard extra bits and no defect found. Accepted note.
- NOTE repeated RMW to same registers mirrors libphy sequence; accepted.
- Hand-verified all expected values: disable AGC FF123456->FF7F3456/10->90/54->55; enable AGC FF203456/90/0; close_pa true FFFFFBFF/FFFFFFEB, false FFFFF3FF/14; fft(1,0xAB)=0AB80000; rx sense(5) 02FFFFFF/FFFFFF05/bit9 clear, (0) bit9 set; tx_state(2) 00404000/80000000/00000080/FFFFFF3F; mock index map 17 distinct addresses and assert default.

Gate verified in isolated worktree at HEAD+this change: check ok, 523 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
