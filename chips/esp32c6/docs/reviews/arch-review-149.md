# Architecture review 149: C6 secure Thread attach radio loop

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) review of
`chips/esp32c6/thread_radio.blood` lines 1-129: new `C6ThreadRunStats` and
`c6_thread_attach_probe(cfg, key, duration_ms, max_polls)` running the
net.thread secure attach loop over the C6 802.15.4 radio. Helper contracts were
taken from arch-review-14..19.

Final verdict: APPROVE WITH NOTES, then APPROVE WITH NOTES after follow-up; no
open blocker/high/medium findings.

Resolved during review:
- Medium: TX drain loop could run unbounded if next_tx kept returning Some;
  fixed with `drained < 8u32` per 10 ms tick (remaining fragments continue next
  tick), documented in function doc.
- Low: hard-coded 16 MHz tick values replaced with
  `C6_SYSTIMER_TICKS_PER_US * 1000` from time.blood; duration clamped to 60 s
  and documented.

Accepted notes/ceilings: caller must run full PHY calibration and use this as
an idle-bench operation (retunes radio to 802.15.4); RX re-armed after TX and
after each polled frame; radio init failure returns zero stats (frames_tx=0);
timer advances use truncated ms deltas.

Hardware evidence (C6 `/dev/cu.usbmodem3101`, DeviceVerify W command):
`ack thread_c6_loop ok=0 frames_tx=3 tx_ok=3 rx_frames=0 rx_accepted=0
timeouts=2 attempts=3 attached=0 us=3007243`. `ok=0/attached=0` is expected
with no Thread peer; `frames_tx=3 tx_ok=3` proves secure broadcast Parent
Request TX and 1 s timeout/retry over the C6 radio. 65 s capture 2052 bytes, no
panic/WDT/backtrace.

Author validation: blood check ok, blood lint 0 findings, blood test 465 passed.
