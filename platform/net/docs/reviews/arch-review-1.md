# Architecture review 1: pure-Blood IPv4/UDP core and loopback echo

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `platform/net/{package,ipv4,udp,loopback}.blood` (337 lines) and integration
diffs (`workspace.blood` + platform/net member, DeviceVerify package dep `net`,
`main.blood` boot `loopback` self-test log).

Initial verdict APPROVE WITH NOTES, no blocker/high. Verified RFC 1071 checksum
and known vector, odd tail high-byte padding/carry fold; IPv4 parse rejects
short/version/IHL/total_len/checksum; build/parse roundtrip; UDP pseudo-header
checksum, zero checksum semantics, 0xFFFF on computed zero, build/parse and
corruption rejection; loopback endpoint/port swap, payload copy, checksum
recompute, buffer guards; caps: [] pure package; workspace/dep wiring.
Low finding: loopback accepted fragmented IPv4. Fix: reject
`(flags_frag & 0x3FFF) != 0` (MF+offset; DF allowed) and add fragment test.

Re-review CHANGES REQUESTED MEDIUM: fragment test reused 32-byte reply buffer
for 33-byte reply, so None could come from buffer guard. Fix: 64-byte
`target`/`frag_reply`, assert unfragmented request succeeds with bytes=33 then
fragmented copy returns None with same buffer. Fresh re-review APPROVE WITH
NOTES; medium resolved. Low notes: only MF=0x2000 tested (mask covers offset);
test assumes n<=64 (self-test builds 33 bytes).

Evidence: check/lint 0; net 5 tests passed; DeviceVerify 13 tests passed; root
387 passed; riscv32imac DeviceVerify build/flash/boot serial shows `loopback=1`
and all existing checks, 60 s port gate passed.
