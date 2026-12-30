# Architecture review 5: TCP header/checksum codec and state transitions

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `platform/net/tcp.blood` (190 lines) and DeviceVerify boot `tcp` log.

Initial verdict APPROVE WITH NOTES. Verified TCP 20-byte header parse/build
fields, data offset/header bounds, payload offsets, IPv4 pseudo-header checksum
and IPv6 upper checksum (next header 6), odd tail/fold/complement, build IPv4/6
checksum fill, SYN IPv4/IPv6 self-test, corrupt checksum test, and state table.
MEDIUM finding: FinWait1+ReceiveAck and FinWait2 were unreachable (active close
could not complete via ACKs). Fix: added `(.FinWait1, .ReceiveAck) =>
.Some(.FinWait2)`; self-test now Closed->SynSent->Established->Close->FinWait1
->ReceiveAck FinWait2->ReceiveFin TimeWait->Timeout Closed. Low fixes: comment
documents zero checksum encoded 0xFFFF is harmless for TCP; corrupt test zeros
both checksum bytes 16/17. Fresh re-review verdict APPROVE, no new issue.

Evidence: check/lint 0; net 15 tests passed; DeviceVerify 13 passed; root 397
passed; riscv32imac build/flash and boot log `tcp=1` (see app evidence).
