# Architecture review 14 — non-blocking USB serial logging

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh review subagent with follow-up to verify no remaining retry paths).

## Verdict: APPROVE (no blocker/high/medium/low findings)

The demo hung ~2 s after boot when no host was reading the USB-Serial-JTAG CDC
port: `serial_write_str`/`serial_write_u64` retried with
`purebloodedrtos.delay(1)` while holding the log mutex; with the TX FIFO full
the game/audio tasks stalled permanently. Fix: write while
`usb_serial_jtag_try_write_byte` accepts bytes, break on full, flush only when
something was written; removed `SERIAL_TX_RETRY_TICKS`. Added an AGENTS.md rule.

Files/ranges read:
- `blood/firmware.blood`: 1-95, 405-429, plus full diff
- `AGENTS.md`: 1-10, plus full diff
- skill file: 1-200

Hardware verification: final build flashed; waited 10 s with no host reader;
opening raw serial showed frames `f=240`, `f=300` and `audio ok`, proving tasks
kept running. Validation: check ok; lint 0 findings; 16/16 tests pass; build ok
(image 320400 bytes). Boot-time early logs still use the bounded spin path.
