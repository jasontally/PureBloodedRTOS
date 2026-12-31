# Architecture review 150: C6 Thread probe wired to ThreadNetState/pump

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) review of
`chips/esp32c6/thread_radio.blood` (~150 lines): `c6_thread_attach_probe` now
creates `net.ThreadNetState`, drains `st.lp` TX, polls RX via
`net.thread_net_pump_frame` (MLE to attach runtime, non-MLE UDP ingested into
ThreadNetState), sets `st.lp.timeout_ms = 1000`, and returns stats `udp_tx`
(st.tx_datagrams) and `udp_rx` (st.rx_datagrams).

Final verdict: APPROVE after follow-up (initial APPROVE WITH NOTES). No open
blocker/high/medium findings.

Resolved during review:
- Low: doc now says RX polls into thread_net_pump_frame (MLE/UDP routing).
- Low: doc states udp_tx counts datagrams queued by other code sharing the
  state; probe itself sends only MLE attach frames.
- Behavior: probe overrides ThreadNetState's default 5000 ms loop timeout to
  1000 ms so a 3 s window exercises 1 s timeout/retry.

Verified: bounds (frame 256, fn1/tn <=125, rxbuf 125, plain 256), 60 s clamp,
8 TX drains per 10 ms tick, SYSTIMER ticks from C6_SYSTIMER_TICKS_PER_US,
RX re-arm after poll/TX, MLE timer bookkeeping, stats, no hang.

Hardware evidence (C6 `/dev/cu.usbmodem3101`, final image SHA-256
`3280c1bfac5c2e77226591c821d60cfbc6216b5789bb0dde34fdae12190cb210`):
`ack thread_c6_loop ok=0 frames_tx=3 tx_ok=3 rx_frames=0 rx_accepted=0
timeouts=2 attempts=3 attached=0 udp_tx=0 udp_rx=0 us=3008036`; 65 s capture
2153 bytes, no panic/WDT/backtrace. ok=0/attached=0 expected with no Thread
peer; TX/retry and idle-bench cleanliness proven.

Author validation: blood check ok, blood lint 0 findings, blood test 468 passed;
target purebloodeddeviceverify.main builds for riscv32imac.
