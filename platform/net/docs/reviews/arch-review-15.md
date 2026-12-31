# Architecture review 15: Thread MLE UDP runtime loop

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`platform/net/thread_runtime.blood` (~262 lines) and the MLE decrypt failure
zeroing update in `platform/net/thread_mle.blood`, with complete helper and
test cross-checks across thread_mle, thread_attach, thread_mle_tlvs, thread_net,
aes_ccm, ipv6, udp, sixlowpan, and ipv4.

Final verdict: APPROVE WITH NOTES. No blocker/high findings open; every file in
the review scope was read to EOF by the final pass.

Resolved during review:
- Medium: Parent Request destination fixed to link-local All Routers ff02::2,
  matching OpenThread SendParentRequest; removed caller dst.
- Medium: test silent `?? return` replaced with let-else assert-false failure.
- Medium: mle_decrypt_message failure now zeroes the full ciphertext+MIC region
  in plain_out, matching its comment.
- Low: runtime detach clears challenge/candidate; start_attach clears candidate/
  has_candidate/parent_ext on successful start so retries are clean.
- Verified: secured MLE suite/control/header/AAD/nonce; destination/source
  checks; command and attach-state gates; peer parent_ext binding; frame counter
  increment only on successful encrypt; UDP payload/decrypt buffer bounds;
  tampered-MIC rejection leaves state unchanged; 6LoWPAN/IPv6/UDP parser bounds.

Accepted notes / ceilings:
- Medium: link_frame_counter is not updated and no neighbor frame-counter replay
  check exists; must close before neighbor tables ship.
- Info: runtime test uses one key on both sides; retest with separate provisioned
  peer key when provisioning exists.
- Out of scope: timers/retransmissions/key rollover, UDP socket loop, C6 radio
  binding, neighbor-table security state.

Author validation: blood check ok, blood lint 0 findings, blood test 458 passed.
