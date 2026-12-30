# Architecture review 9 — nonblocking USB-Serial-JTAG console

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh read-only sessions).
Scope: `console.blood` 138-205, `live_tests.blood` 15-42/75-125/215-245/298-332.

## Verdict: APPROVE WITH NOTES (no blocker/high/medium/low findings)

Removed the 100,000-poll USB TX FIFO busy-spin (`USB_TXFIFO_SPIN`). The USB
console now checks `TXFIFO_FREE` once per byte and drops the remainder of that
write call when the host has not drained the FIFO; it flushes only if at least
one byte was written. UART remains a bounded spin. Added mock `usb_tx_free`
control and a FIFO-full test proving zero output / no extra flush for dropped
calls and normal output after the FIFO frees.

Notes accepted: `write_line` makes two flushes (text + newline); test helper
`i2c_write_at` traps on out-of-range index as accepted test failure mode.

## Finish gate

Run from `/Users/jtally/blood/PureBloodedESP32S3`:

- `blood check .` -> `ok: check`
- `blood lint .` -> `ok: 0 lint findings`
- `blood test .` -> `ok listed=0 picked=20 executed=13 passed=20 failed=0 skipped=0 refused=0 cached=7`

## Follow-up fix (same day)

Hardware capture of commit `0c12a8d` showed normal >64-byte log lines truncated
when the TX FIFO filled between host IN transactions. Fix:

- Restored bounded blocking `usb_serial_jtag_write_bytes`/`_write_u64` and
  `Console.UsbSerialJtag` for boot/standalone callers; the exhausted spin drops
  the remainder of that call and is documented as a known ceiling.
- Added public nonblocking `usb_serial_jtag_try_write_byte`; WorldFlip's Serial
  adapter loops with `try_write_byte` plus RTOS `delay(1)` when started, then
  flushes once, so slow-host retries yield instead of busy-spinning without
  truncating lines.
- Mock control `usb_tx_free` and test verify try-write rejection with full FIFO
  and acceptance when free.

Reviewer follow-up: APPROVE WITH NOTES; medium truncation ceiling documented;
all host gates pass (check ok, lint 0, 20 tests passed).
