# Architecture review 20: Thread MAC broadcast ACK-request fix

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) reviewed the
`platform/net/thread_service.blood` change in the same chunk as
`chips/esp32c6/thread_radio.blood` (recorded in
chips/esp32c6/docs/reviews/arch-review-149.md).

Verdict: APPROVE WITH NOTES; no open blocker/high/medium findings.

Change: `thread_service_wrap_lowpan` checks all 8 wire destination bytes for
0xFF and passes `ack_request = !bcast` to `i154_build_secured_data_frame`.
Parent Request broadcast (0xFFFF...FFFF) no longer requests a MAC ACK; unicast
Child ID Request still does. Tests assert Parent Request `!ack_request` and
Child ID Request `ack_request`.

Why: hardware C6 probe initially reported `frames_tx=3 tx_ok=0`; broadcast
Parent Request had ACK-request set, so c6_zb_tx waited for an ACK no peer sends
and timed out. After the fix hardware reported `frames_tx=3 tx_ok=3`.

Author validation: blood check ok, blood lint 0 findings, blood test 465 passed.
