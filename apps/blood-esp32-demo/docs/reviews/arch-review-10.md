# Architecture review 10 — S3 demo entry over shared blooddemocore

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: blood/package.blood, blood/linker.ld, blood/platform.blood lines 1-105/555-615/630-770/900-918, core/adaptive.blood 1-246.

## Verdict: APPROVE WITH NOTES

- LOW core/adaptive.blood:183 — redundant `blooddemocore.` qualifier inside namespace. Harmless.
- LOW core/adaptive.blood:130-174 — symbols defined in demo.blood; resolved by `blood check`.
- Scope notes: reviewer did not read the unchanged middle of platform.blood or adapter/driver consumers; link-time stack ASSERT and framebuffer/DMA addresses verified consistent.

Round 1 medium (shared library under apps/) fixed by moving adaptive code into blooddemocore. Round 1 low (stale 24 KiB linker header) fixed to 20 KiB; unused `ui_frame` removed. No open blocker/high/medium findings.

Hardware after flash: one boot banner, 42-46 FPS continuous frames, audio ok, no panic/WDT/backtrace on S3. Gate: check ok, 480 tests passed, lint 0, esp32s3 blooddemo build ok.
