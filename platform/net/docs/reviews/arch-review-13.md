# Architecture review 13: Thread MLE TLVs and attach flow

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviews with
OpenThread source cross-checks of:
- `platform/net/thread_mle_tlvs.blood` (~298 lines): MLE TLV builders/readers,
  Timestamp packing, whole-sequence validator.
- `platform/net/thread_attach.blood` (~445 lines): Parent Request/Parent
  Response/Child ID Request/Child ID Response builders/parsers and the
  Idle -> ParentRequest -> ChildIdRequest -> Attached state machine.

Final verdicts: APPROVE WITH NOTES for both files. No blocker/high/medium
findings open.

Resolved during review:
- Medium: parent Challenge accepts OpenThread RxChallenge 4..8 bytes and stores
  length; Child ID Request echoes and parses variable response length.
- Medium: MTD Child ID Request builder adds Address Registration before TLV
  Request (caller omits Route); FTD/non-sleepy subset documented.
- Medium/High: Child ID Response requires Network Data TLV; missing data now
  rejects instead of reporting a flag.
- Medium: Child ID Request `_ex` adds sleepy Supervision Interval and non-zero
  Active/Pending Timestamp TLVs.
- Medium: MLE Frame Counter is optional and defaults to Link Frame Counter in
  Parent Response and Child ID Request parsers (OpenThread
  ReadFrameCounterTlvs); malformed MLE counter length fails closed.
- Low: Mode TLV forces reserved bit (OpenThread DeviceMode::Set); Timestamp
  pack is Option and rejects >48-bit seconds / >0x7FFF ticks; 8-byte challenge
  echo documented (our TxChallenge is always 8); Reject is caller-mapped (no
  OpenThread attach counterpart); invalid-state responses return None and are
  ignored by caller; Announce/UDP/timers/neighbor security/datasets caller-owned.
- OpenThread cross-check confirmed: TLV type numbers 0-27, DeviceMode flags,
  ScanMask bits, LeaderData 8-byte big-endian layout, Connectivity core 7-byte
  layout, RxChallenge 4..8, TxChallenge 8, MeshCoP Timestamp 48s/15t/1auth
  layout, RouterIdMatch 0xFC00 mask, Parent Request/Response and Child ID
  Request/Response mandatory TLVs and ordering.

Accepted low notes: 4..8 challenge bounds and RouterIdFromRloc16 body were not
re-read in the final session (confirmed in earlier sessions/headers); requested
TLV list cap 16 fails closed; optional Time Parameter/CSL TLVs and Child ID
Response Active/Pending timestamps are caller/scope omissions; attach Timeout
is caller-driven and not a direct OpenThread timer mapping.

Author validation: blood check ok, blood lint 0 findings, blood test 455 passed.
