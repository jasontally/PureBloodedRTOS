# Architecture review 52: DeviceVerify Thread UDP/IPv6 coverage command

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) review of:
- `apps/PureBloodedDeviceVerify/thread_check.blood`: new `thread_net_smoke()`
  using pure net.ThreadNetState ops (two IPv6 UDP sockets, bind 7777, loopback
  send/recv byte compare, remote link-local send, assert tx_active and one
  secured frame popped with tx_active false, close, stats) + host test.
- `apps/PureBloodedDeviceVerify/main.blood` Thread-only changes (WPA2-PSK WIP
  excluded): UART `U` kind 10 runs `thread_net_smoke()` printing
  `ack thread_udp ok=0|1`; parser doc/help include `thread_udp`; malformed
  `U 1` rejected in parser test; `W` output adds `udp_tx=`/`udp_rx=`.

Final verdict: APPROVE after follow-up (initial APPROVE WITH NOTES). No open
blocker/high/medium findings.

Resolved during review:
- Low: smoke failure paths return false without `assert false` so device `U`
  can ack ok=0 cleanly.
- Low: asserts exactly one frame emitted (`!tx_active` after pop).
- Low: doc states pure ThreadNetState/provider check only, not C6 radio/peer.

Accepted note: smoke proves pure UDP/IPv6 provider logic, not radio/peer UDP.
Parser strictness, help consistency, handler return/ack, W fields verified.

Hardware evidence (final image SHA-256
`3280c1bfac5c2e77226591c821d60cfbc6216b5789bb0dde34fdae12190cb210`, C6):
boot `thread_attach=1`; commands W/U/V/S returned `ack thread_udp ok=1`,
`ack thread_c6_loop ok=0 frames_tx=3 tx_ok=3 ... udp_tx=0 udp_rx=0`,
`ack thread_loop ok=1`, `ack status`; 65 s capture 2153 bytes, 0 reopen, no
panic/WDT/backtrace.

Author validation: blood check ok, blood lint 0 findings, blood test 468 passed;
target purebloodeddeviceverify.main builds for riscv32imac.
