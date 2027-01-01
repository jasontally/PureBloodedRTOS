# Architecture review 20 — host touch injection for the S3 demo

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`), chunk covering three files: chips/esp32s3/console.blood, apps/blood-esp32-demo/blood/platform.blood and apps/blood-esp32-demo/blood/firmware.blood (diff hunks; see review 63 for the chip file).

## Verdict: APPROVE WITH NOTES

- LOW chips/esp32s3/console.blood: `usb_serial_jtag_rx_ready` is added but not called in this change; kept as the chip console RX pair (mirrors the C6 console).
- LOW platform.blood `set_root` result discarded: a full 32-slot root table drops the first touch command; accepted (same contract as other pinned roots and the demo has spare slots).
- LOW platform.blood latching: after the first `T` command the CST816 is not read until reset. Documented in the comment.
- LOW firmware.blood parser rejects trailing spaces after the third number; exact command form only. Accepted.
- No blocker/high/medium findings.

Fixes after review: added `@derive(Copy)` to `SimTouch` (clears `unmarked_copy` lint advice) and documented the until-reset latch on both demo entries.

Gate (rv64 compiler, stdstore-v29-rv64): check ok, lint 0 findings, tests 4/4 passed for the two demo packages. The instrumented S3 demo image booted on hardware and answered `T <x> <y> <down>` with `SIM` echoes and `touch down/up` logs; the same commands drove the README GIF.
