# Architecture review 11: Thread protocol building blocks (MLE/TLV, Network Data, Dataset, commissioning)

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`platform/net/thread.blood` (complete, ~441 lines): MLE command/TLV framing,
Network Data Prefix TLV + Border Router/6LoWPAN Context sub-TLVs build/parse,
MeshCoP Operational Dataset TLV parse/build, and commissioning state machine.

Final verdict: APPROVE WITH NOTES. No blocker/high/medium findings open.

Resolutions:
- High MLE command values were off: verified against OpenThread
  mle_types.hpp and corrected (LinkReject 3, Advertisement 4, Update 5,
  UpdateRequest 6, DataRequest 7, DataResponse 8, ParentRequest 9,
  ParentResponse 10, ChildIdRequest 11, ChildIdResponse 12,
  ChildUpdateRequest 13, ChildUpdateResponse 14, Announce 15,
  DiscoveryRequest 16, DiscoveryResponse 17, LinkMetrics 18/19, LinkProbe 20);
  pinned in tests.
- Medium dataset parse skipped malformed known TLV lengths despite doc: known
  types with bad length/page now fail closed (return None); test added.
- Medium dataset build did not validate network_name_len: now requires 1..16;
  test added.
- Low prefix trailing bits now masked to prefix_len and tested; context_id 0
  omission tested; zero prefix length documented.
- Notes accepted: some length checks redundant after rejection block; security
  policy build copy could be simpler; pure protocol/data module, C6 radio/MAC and
  MLE security remain separate later layers.

Author validation: blood check ok, blood lint 0 findings, blood test 445 passed.
