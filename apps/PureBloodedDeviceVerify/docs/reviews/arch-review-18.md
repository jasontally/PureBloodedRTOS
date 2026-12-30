# Architecture review 18: dependency pin bump

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`package.blood` lines 1-17 and `package.lock` lines 1-100: APPROVE. Manifest
and lock agree on purebloodedrtos 8adbecf, esp32c6 7f3228f, bsp and board
2bec093; 11 locked deps; no findings. Hash/fetch and build were not rerun by
reviewer.

Changes:
- `package.blood` / `package.lock`: bump purebloodedrtos (C6 interrupt tick),
  esp32c6 (RF helpers + vector linker), bsp and board (C6 pin bump).
  Refreshed with blood-dev-new10 pkg lock (11 verified deps).

Evidence:
- check ok; lint 0 findings.
- DeviceVerify image with new pins booted self-tests, UART H ack, 60s gate
  bytes=2298 panic=0 port_present=True.
