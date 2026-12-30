# Architecture review 9: hoisted source-column table for adaptive scaling

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: short `cols`
silently yields zeroed row (precondition; caller always fills w columns); same
short-cols precondition in build_source_columns. Verified limit/sentinel
bounds, test arithmetic, and buffer sizes (448 cols, 224 row words).

Changes:
- `main.blood`: `build_source_columns(fit, cols)` precomputes each panel
  column's source core x once (0xFFFF border sentinel); `fill_display_words`
  takes `cols` and looks up source pixels directly instead of per-pixel Q16
  multiply/bounds; demo_task builds `src_cols[0..w]` once; tests updated.

Evidence:
- Host gates: test 2/2 passed; check ok; lint 0 findings.
- C6 hardware: frame time improved from ~136-153 ms to ~104-123 ms (near the
  pre-scaling ~100 ms); hashes unchanged; fit=368 off=0,40.
- Camera frame shows same scaled UI; 60 s gate bytes=3446 panic=0
  port_present=True, reached frame 510.
