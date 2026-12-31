# Architecture review 21: Thread UDP/IPv6 device provider and std.sys.Net layer

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) reviews of new
`platform/net/thread_net_device.blood` (~657 lines) in two chunks, plus the
`platform/net/thread_service.blood` generic lowpan queue change:
- Chunk 1 (lines 1-370): pure Thread UDP/IPv6 state/ops, socket table, bind,
  loopback delivery, 6LoWPAN/IPv6/UDP build, remote queue, ingest, recv/close,
  and `thread_service_queue_lowpan` / `queue_mle` refactor.
- Chunk 2 (lines 371-657): `ThreadNetCtrl` service, mutex-backed
  `ThreadNetStore`, `ThreadNet: std.sys.Net` UDP/IPv6 layer, and std.sys.Net
  host test.

Final verdicts: Chunk 1 APPROVE WITH NOTES; Chunk 2 APPROVE after follow-up.
No open blocker/high/medium findings.

Resolved during review:
- Medium: non-link-local remote destination now fails ENOTSUP before lowpan
  build (not EMSGSIZE).
- Medium: `tx_datagrams` increments only after successful loopback delivery or
  remote queue; failed EAGAIN is not counted.
- Low: second `bind` on an already-bound socket returns EINVAL.
- Low: loopback, ingested, and ThreadNet layer receive tests compare all 5
  payload bytes; remote TX test opens the secured frame and asserts parsed
  lowpan/IPv6/UDP src port (auto-bound), dst port 4242, and payload bytes.
- Low: dead unused lowpan build in test removed.

Accepted notes/ceilings: UDP/IPv6 (`IpFamily.V6`, `SockKind.Datagram`) only;
socket table fixed at 4 with synthetic raw FDs 9000..9003; `recv_from` never
blocks (EAGAIN when empty) even after `set_nonblocking(false)`; TCP, listen,
accept, connect, send/send_from/send_vectored2/recv_upto/shutdown_write fail
ENOTSUP; native_fd/try_sendfile_os return None; remote destinations are
link-local only; remote RX enters through `thread_net_ingest_lowpan` and is not
yet wired to radio/service generic RX; loopback to an unbound port returns Ok
and counts a drop. Fail-closed negative-path tests remain a noted test gap.

Author validation: blood check ok, blood lint 0 findings, blood test 467 passed;
`purebloodeddeviceverify.main` still builds for riscv32imac.
