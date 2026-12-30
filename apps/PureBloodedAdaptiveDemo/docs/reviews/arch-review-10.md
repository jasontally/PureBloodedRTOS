# Architecture review 10: dependency pin bump

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`package.blood` lines 1-17 and `package.lock` lines 15-99: APPROVE. Manifest
and lock agree on purebloodedrtos 8adbecf, bsp/board 2bec093, esp32c6
7f3228f; 11 locked deps; no findings.

Changes:
- `package.blood` / `package.lock`: bump purebloodedrtos (C6 interrupt tick),
  bsp/board (C6 pin bump), esp32c6 (RF helpers + vector linker). Refreshed
  with blood-dev-new10 pkg lock (11 verified deps).

Evidence:
- check ok; lint 0 findings.
- Demo image booted with fit=368 off=0,40 detail=2, frames 106..110 ms,
  panic=0.
