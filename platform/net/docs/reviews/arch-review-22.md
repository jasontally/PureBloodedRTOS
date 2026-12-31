# Architecture review 22: ThreadService RX lowpan split and ThreadNet pump

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) review of:
- `platform/net/thread_service.blood` ~185-330: `ThreadRxInfo`,
  `thread_service_rx_lowpan` (MAC auth/decrypt, key index/dest, link replay,
  6LoWPAN reassembly to caller buffer, is_mle via thread_parse_mle_udp),
  `thread_service_process_mle`, `thread_service_rx_frame` wrapper.
- `platform/net/thread_loop.blood` ~110-145: `thread_loop_note_rx_accepted`
  bookkeeping helper used by thread_loop_rx and ThreadNet pump.
- `platform/net/thread_net_device.blood` ~360-405 and pump test: new
  `thread_net_pump_frame` routes MLE to process_mle + loop note and non-MLE UDP
  to ingest_lowpan; test builds secured UDP frame and pumps it, asserts bytes.

Final verdict: APPROVE after follow-up (initial APPROVE WITH NOTES). No open
blocker/high/medium findings.

Verified behavior matches prior rx_frame (arch-review-18/20):
- Neighbor link counter commits before MLE MIC/replay checks.
- Fragment size cap 256, tag/size/offset order checks, write bound, and
  parse_fragment source bounds (sixlowpan.blood checks off+plen<=size and hdr
  length) are safe.
- lowpan_out length checked; non-MLE is consumed with MAC/reassembly state but
  rx_frame returns false; process_mle does not re-open MAC frame.
- is_mle requires thread_parse_mle_udp, which checks hop limit 255 and MLE UDP
  ports 19788; no double MAC/reassembly.
- thread_net_pump_frame captures in_parent before rx, updates loop timer only
  on accepted MLE, routes non-MLE to ingest_lowpan.

Author validation: blood check ok, blood lint 0 findings, blood test 468 passed.
