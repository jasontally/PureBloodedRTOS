# Architecture review 1: adaptive demo core

Reviewer: fresh Haiku 5.5 session (opencode-go/claude-haiku-5-5#low).
Files read: `package.blood`, `layout.blood`, `state.blood`, `render.blood`,
`main.blood`, `README.md`, `AGENTS.md` (all in full).
Verdict: APPROVE WITH NOTES.

Resolved:
- Medium width > 448 panel: `main.blood` now rejects width > 448 / zero with a
  clear message; README states the row-buffer ceiling.
- Low errors: board init/draw still return error codes after logs; touch poll
  logs its first error instead of failing silently.
- Low `reset_count` is now incremented on Reset taps and asserted in the test.
- Low render test now verifies first and last pixel of each row are written and
  bytes past width are untouched.
- Low frame overflow: frame counter wraps modulo 1e9 and phase math bounds it.
- Low layout coverage: test now includes 800x200 and 100x900 shapes.
- Nit trailing semicolon after `namespace` removed.

Hardware verification (ESP32-C6 V2, native Blood riscv32imac):
`screen=368x448 compact=0`, button rects, touch simulation frames 4 and 6,
`sim_done play_count=2`, no panic/WDT during capture.
Tests: `blood-dev test` 4/4, check ok, lint 0.
