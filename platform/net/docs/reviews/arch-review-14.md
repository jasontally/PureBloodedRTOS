# Architecture review 14: Thread net state/address/route and C6 adapter

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviews of:
- `platform/net/thread_net.blood` (~416 lines): Thread config/state/roles,
  attach/detach/promotion, link-local/ML-EID/RLOC derivation, next-hop/context
  lookup, MLE UDP/IPv6/6LoWPAN encapsulation and 802.15.4 frame build/parse.
- `chips/esp32c6/thread_radio.blood` (~29 lines) and `chips/esp32c6/package.blood`:
  C6 Thread adapter over c6_zb_radio_init/tx/rx_start with `net` dependency.

Final verdicts: APPROVE WITH NOTES for both review sessions. No blocker/high/
medium findings open.

Resolved during review:
- Medium: attach/router/leader require canonical RLOC16 (Router ID <=62, reserved
  bit 9 clear); parent low 9 child bits must be zero for router parents; child ID
  is nonzero low 9 bits. Tests reject 0x1601, 0x1600, 0x1035 mismatch, 0x1401
  parent-with-child-bits, 0xFC00/0xFFFE Router ID 63.
- High: happy-path tests no longer use silent `?? return`; every Option unwrap
  uses `let Some(x) = expr else { assert false; return }`, so None fails tests.
- Low: config requires `has_pan_id`; net builder enforces 21-byte header + lowpan
  <= 125-byte PSDU with over-limit test; C6 adapter uses `C6_ZB_MAX_PSDU` and
  `requires C6_ZB_MAX_PSDU == 125u64`; PSDU/FCS comment corrected.
- OpenThread cross-check confirmed: kUdpPort 19788, kMleHopLimit 255, U/L IID
  toggle, RLOC IID 0000:00ff:fe00:xxxx, kMaxChildId 511 (bit 9 reserved),
  kMaxRouterId 62/invalid 63, RouterIdMatch mask 0xFC00, IsRouterRloc16,
  6LoWPAN dispatch 0x41, 802.15.4 FCF/PAN-compression header length 21.

Accepted notes: detach keeps leader data for re-attach (undocumented); Router/
Leader off-mesh next-hop None is the documented ceiling; UDP socket loop/timers,
neighbor security state, and 802.15.4 link-layer MAC security remain separate
layers; C6 adapter is compile/host-gated only because the S3 peer is unresponsive.

Author validation: blood check ok, blood lint 0 findings, blood test 457 passed.
