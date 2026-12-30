# Architecture review 4: C6 runner on shared Ichor/Crimson core

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):
- First pass on row-streaming runner consuming blooddemocore: APPROVE WITH
  NOTES (low: long-press comment mismatch, literal 360/180, no long-press
  test).
- Re-review after continuous loop, constant clamp/center, comment fix and
  long-press test: APPROVE WITH NOTES (low: remaining literals, repeated
  error catch list, split-render comment, odd height; none blocking).

Changes:
- Removed old separate layout/render/state demo files.
- New C6 lower-layer runner in `main.blood`: allocates core 360x360 packed
  framebuffer + 8192-word state, passes empty background cache (low-memory),
  applies C6 Capabilities -> Low detail, maps touch into centered core area,
  renders with `frame_impl` parts 0/1, streams rows 2-at-a-time with black
  border, starts silent (`P_VOL_LEVEL=0`), runs continuously printing timing
  and hashes. Named drag/long-press/mode constants and split-render comment.
- Depends on blooddemocore Git rev 1edd7524a40bcd65ca7445dc01dd1b76248a4ba7.

Evidence:
- `blood-dev test --frozen`: 2/2 passed; check ok; lint 0 findings.
- riscv32imac build ok: text 152828, data 8, bss 384.
- Flashed to C6 at 0x100000; 60 s gate: port present, frames 1..230 at
  243-265 ms (~4 fps), varying hashes, no panic/WDT/backtrace.
