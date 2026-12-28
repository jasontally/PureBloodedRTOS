# Architecture review 9 — stack high-water refresh and query

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh read-only sessions).
Scope: `port/esp32s3.blood` 15-55, 185-300, 318-367; target `std/port.blood` 160-200, 260-355.

## Verdict: APPROVE WITH NOTES (no blocker/high/medium open)

Added `refresh_stack_high_water()` scanning std.port 0xA5 watermarks for every
live context under the port lock and storing base/top/unused words through
`kernel.task_set_stack_bounds`; `stack_high_water_words(name)` returns the last
refreshed mark (0 when absent/unmeasured). Reviewer confirmed slot-to-task-id
mapping (`slot+1`), clear-before-destroy in `destroy_context_slot`, and zombie
reap ownership clearing only when `c == z.ctx`; moved scan remains under lock
deliberately to prevent stack-free race, and missing values conservatively
report 0. Low notes: `context_slot_for(0)` callers guard nonzero; base+size u32
safe in current address window; `register_context` trap path acceptable.

## Finish gate

From `PureBloodedRTOS` with rebuilt `/tmp/stdstore-pureblooded`:

- `blood check .` -> `ok: check`
- `blood lint .` -> `ok: 0 lint findings`
- `blood test .` -> `ok listed=0 picked=91 executed=12 passed=91 failed=0 skipped=0 refused=0 cached=79`
