# Architecture review 9: IEEE 802.15.4-2015 MAC frame header codec

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed new
`platform/net/ieee802154.blood` (198 lines): pure-Blood 802.15.4-2015 MAC data
frame header build/parse for the Thread/6LoWPAN milestone. Initial verdict
CHANGES REQUESTED: high suspected non-mut let mutation (toolchain-version
false positive: installed Blood v0.0.26 rejects `let mut` and accepts plain
`let` reassignment; compiler gate passed), medium thin coverage. Fixes: added
extended-address build/parse test (FCF 0xDC11 bytes 11 DC, header23 total25),
PAN-compression-off/source-PAN-present, frame_pending, truncated extended
parse, IE-present, reserved dest mode1, reserved type4, too-small out rejects;
reworded version doc note. Fresh re-review verdict APPROVE WITH NOTES, no
new blocker/high/medium.

Verified FCF bits (type0-2, security3, pending4, ack5, PAN compression6, seq
suppression8, IE9, dest mode10-11, version12-13, src mode14-15), little-endian
fields, PAN compression rule (omit source PAN only when both modes nonzero;
documented behavior), bounds checks, test values. Security/IE payloads
rejected as documented ceiling; FCS left to radio. Validation: check ok,
lint0, platform/net 20 passed, root 415 passed; target image unchanged
c58401c7546a5e5a2938d3b3cc8b138928a36037993ac7224936a49ab70b8d3f (unused codec
stripped; no reflash).
