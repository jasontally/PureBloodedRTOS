# Architecture review 59: generic radio time-slicing scheduler

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`platform/radio/scheduler.blood` and `platform/radio/package.blood` (new
platform-neutral package): slot bitmask 0..7, `scheduler_step(now_us)` ->
Idle / Keep / Switch, round-robin preemption after `quantum_us` when another
slot wants, immediate switch on active slot release, clock-backwards safety,
switches/preemptions counters, unit tests.

Final verdict: APPROVE WITH NOTES. No blocker/high/medium code findings.

Notes addressed:
- Masked `wants` to the valid 8 slot bits in `scheduler_next` and preemption
  check so stray high bits cannot produce an invalid state.
- Fixed comment wording ("unwanted active slot").
- Public state fields remain readable for the platform backend/tests; the
  mutating API is the intended write path.
- Reviewer's local gate run used the official toolchain without the fork
  target std, so workspace load refused; author gate with
  `/tmp/blood-dev-v29-final` + `/tmp/stdstore-v29-final`: check ok,
  474 tests passed, 0 lint findings.

Hardware evidence: C6 UART `X` (final image SHA-256
`03d156e931e6a30ac52bd66833fa01b1f712e88923354da78df2cb26e06d11b3`):
`ack coex ok=1 slices=24 wifi_ok=2 ble_ok=15 zb_ok=7 sched_sw=5 preempt=4
hw_sw=5 hw_stops=4 hw_fail=0 us=44492`; 60 s reboot gate clean.
