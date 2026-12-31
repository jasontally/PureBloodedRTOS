# Architecture review 18: net.thread service with secure MAC, replay and fragmentation

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) reviews of:
- `platform/net/thread_service.blood` (~433 lines): net.thread service layer
  composing MLE runtime, neighbor replay table, secure 802.15.4 MAC frames, and
  6LoWPAN TX/RX fragmentation (88-byte aligned FRAG1/FRAGN, in-order reassembly
  up to 256-byte lowpan datagrams).
- `platform/net/thread_runtime.blood` (~264 lines): removed last_mle_rx_counter;
  key_sequence checked after decrypt; parent candidate commits after attach
  steps; full attach test.
- `platform/net/thread_neighbor.blood` changed ranges: upsert returns Option and
  fails closed on full table; tests fill 8 entries and reject ninth.
- `platform/net/thread_mle.blood` tests: silent `?? return` replaced with
  assert-false let-else.

Final verdicts: APPROVE WITH NOTES for fresh service review, fresh
runtime/neighbor review, and confirmation review of thread_mle test fix
(APPROVE). No blocker/high/medium findings open.

Resolved during review:
- High: parent re-seed keeps max existing link/ACK/MLE counters; test preserves
  ACK 99 across Parent Response.
- High: neighbor upsert Option full-table fail-closed; service rejects unknown
  Parent Response when table full before runtime commit; test asserts runtime
  stays ParentRequest/no candidate.
- Medium: service parses plaintext MLE UDP/security header and runs neighbor MLE
  replay before runtime handler; duplicate MLE counter Child ID Response rejects
  with runtime still ChildIdRequest/Detached while link counter advances; test.
- Medium: tx_active checked before runtime mutation in start_attach and
  build_child_id_request; full-table/duplicate tests; runtime key sequence check
  after MIC; parent writes after attach steps.
- Medium: thread_mle test silent returns replaced with assertions.
- Low: dead payload_len check removed; dead check in unfiltered path; TX MAC
  destinations asserted; comments for link-counter-before-MLE-MIC and pre-commit
  queue ceiling and full-table guard.
- Verified: secure MAC wire/canonical ext reversal, nonce reversal, MAC/MLE/link
  counter sync, FRAG1/FRAGN 8-octet alignment, reassembly tag/size/order/bounds,
  PSDU 125 limit, replay/duplicate/full-table paths, host test.

Accepted notes/ceilings: single TX datagram queue and single in-order RX
reassembly buffer; 256-byte lowpan cap; in-order fragments only; attach-state
mutation before queueing covered by tx_active pre-check and bounded size; no
timers/UDP socket loop/C6 binding; runtime single MLE key (no temporary key
rollover); MAC link counter advances before MLE MIC like OpenThread link layer;
wrong-endpoint/tampered Parent Response and IPv6 TX destination test gaps are
non-blocking low/note items.

Author validation: blood check ok, blood lint 0 findings, blood test 462 passed.
