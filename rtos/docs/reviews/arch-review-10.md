# Architecture review 10: shared RTOS port layer and target descriptions

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):
- First pass: APPROVE WITH NOTES (medium: `MAX_STACK_WORDS` hardcoded for
  4-byte words while `spawn` checked word count).
- Re-review after deriving the limit from `PORT_STACK_WORD_BYTES` and
  `MAX_STACK_BYTES`: APPROVE, no findings.

Changes:
- Moved the port implementation from `port/esp32s3.blood` to
  `port/common.blood`; it talks only to `std.port`, takes stack word size from
  `PORT_STACK_WORD_BYTES`, guards cross-core handler registration and
  `start_secondary` with `PORT_DUAL_CORE`, and has generic target comments.
- `port/esp32s3.blood` is now a 13-line target description
  (`PORT_DUAL_CORE = true`, `PORT_STACK_WORD_BYTES = 4`).
- Docs describe the shared layer + per-target description split, with
  compiler runtime `std.port` as the per-architecture layer (analogous to
  FreeRTOS `portable/<arch>/<port>` files, but pure Blood).

Evidence:
- `blood-dev test --frozen`: 91/91 passed.
- `blood-dev check`: ok; `blood-dev lint`: 0 findings.
- S3 target rebuild was not run here (needs the `pureblooded-target`
  compiler branch); host check covers the port files.
