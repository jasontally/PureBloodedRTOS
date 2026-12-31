# Architecture review 19: net.thread UDP/timer attach loop

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) review of
`platform/net/thread_loop.blood` (~241 lines), with helper contracts read from
thread_service/thread_runtime/thread_attach/thread_neighbor (reviewed in
arch-review-15..18).

Final verdict: APPROVE WITH NOTES, then APPROVE after follow-up. No open
blocker/high/medium findings.

Resolved during review:
- Low: `thread_loop_advance` now resets `elapsed_ms` and returns false for
  `.Failed` too (only ParentRequest/ChildIdRequest can time out).
- Low: duplicate-frame test assertion clarified as MAC replay rejection;
  MLE-level duplicate counter rejection is covered in thread_service
  (arch-review-18).
- Scope gap closed: `thread_runtime_start_attach` accepts `.Idle` and
  `.Failed`; loop only calls it from those states.

Accepted notes/ceilings: timeout cleanup clears active flags/lengths but not
buffer bytes (gated by active flags); detach keeps cumulative counters
`attempts`/`timeouts`/`rx_accepted`/`challenge_counter`; deterministic
challenge is not a security RNG and caller may replace it; radio TX/RX,
monotonic time, and socket delivery remain caller-owned.

Test coverage: timeout to Failed, retry with fresh challenge, fragmented
Parent Response reassembly, MAC replay reject, Child ID Request fragments
drained, Child ID Response attach, attached no-timeout, detach. No silent early
test pass.

Author validation: blood check ok, blood lint 0 findings, blood test 465 passed.
