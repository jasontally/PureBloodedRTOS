# Architecture review 16: Thread neighbor frame-counter/replay state

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`platform/net/thread_neighbor.blood` (~249 lines): per-neighbor key sequence,
next-expected MLE/link/link-ACK frame counters, replay/key reset rules, fixed
8-entry table and tests. OpenThread cross-check against Mle::HandleUdpReceive,
Mac::ProcessReceiveSecurity, neighbor fields and LinkFrameCounters.

Final verdict: APPROVE WITH NOTES. No blocker/high/medium findings open.

Resolved during review:
- Medium: test silent `?? return` lookups replaced with assert-false let-else.
- Medium: lower link key sequence returns Rejected (OpenThread kErrorSecurity);
  same-key lower link counter returns Duplicate only for one-off (fc+1 == stored)
  and Rejected otherwise; MLE lower counter remains Duplicate per MLE handling.
- Low: unused Rejected variant now used; link counter wrap test added; capacity
  literal/constant sync comment added; stale link_rx doc comment corrected.

Accepted scope notes: single 802.15.4 radio (no multi-radio array), fixed
capacity 8 with no removal/aging, no MIC/AES-CCM verification or key derivation
(separate layer), uint32 frame-counter wrap matches OpenThread with key rotation
as defense, Thread 1.2 link ACK counter always maintained.

Author validation: blood check ok, blood lint 0 findings, blood test 460 passed.
