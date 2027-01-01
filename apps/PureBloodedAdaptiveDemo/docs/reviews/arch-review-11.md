# Architecture review 11 — C6 adaptive demo UART touch injection

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`), one file in scope.

Files read: apps/PureBloodedAdaptiveDemo/main.blood diff lines 1-153 (SimTouch, sim_uart_skip/num/apply, RX polling and override in demo_task).

## Verdict: APPROVE WITH NOTES

- MEDIUM main.blood: `sim_present` latches after the first valid `T` command and the CST820 path cannot resume without reset. Fixed by documenting the latch in the command comment; no release command is required for the recording/test harness.
- LOW malformed/out-of-range commands are dropped silently; accepted (same as the S3 demo parser).
- LOW RX loop has no per-frame byte cap; accepted (USB-Serial-JTAG RX FIFO is bounded per frame).
- Parser range checks (x 0..367, y 0..447, down 0..1), overflow guard, buffer-overflow discard and the `else` wrap braces checked; no blocker/high findings.

Gate (rv64 compiler, stdstore-v29-rv64): check ok, lint 0 findings, tests 4/4 for the demo packages. Hardware: the instrumented C6 image booted, answered `SIM` echoes, and entered Ichor Skimmer after a held `T 184 347 1` (long-press 48 frames) plus jump taps; the same commands drove the README GIF.
