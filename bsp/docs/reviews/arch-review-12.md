# Architecture review 12: C6 pin for USB serial RX helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Lock hash version
confirmed by `blood pkg lock`; C6 board package and lock both pin eaba61a
(ESP32-C6 USB-Serial-JTAG RX helpers).

Evidence:
- `blood-dev-new test --frozen`: 15/15 passed; check ok; lint 0 findings.
