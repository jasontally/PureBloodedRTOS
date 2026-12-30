# Architecture review 12 — I2S ring GDMA EOF interrupt helpers

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh read-only review subagent).
Scope: `drivers/dma.blood` 1-30, `drivers/i2s.blood` 82-112/330-445/590-630,
`drivers/drivers_tests.blood` 785-865.

## Verdict: APPROVE WITH NOTES (no blocker/high/medium findings)

Added `GDMA_INT_ENA` (0x10) and `GDMA_OUT_EOF_INT` (bit 1) in the shared GDMA
helpers, plus `i2s_tx_ring_eof_irq_enable`/`ack`/`disable` and matching `I2s`
service methods. `i2s_start_ring_tx_raw` and `i2s_stop_tx_raw` clear the EOF
enable and pending status so stale interrupts cannot fire. Reviewer verified
GDMA register offsets/bit against ESP-IDF `gdma_reg.h`.

## Notes

- Test register offsets are written as `0xC0 + 0x60 + offset` rather than the
  private constants; acceptable because the test also checks the publicly
  meaningful enable/ack/disable behavior.
- `INT_CLR` is write-only on hardware; the fake-MMIO readback only proves the
  write occurred, while hardware behavior is verified on device.
- Channel stride `0xC0` is an existing shared constant; CH1 hardware test
  covers the effective address.

## Finish gate

Run from `/Users/jtally/blood/PureBloodedPlatform/drivers`:

- `blood check .` -> `ok: check`
- `blood lint .` -> `ok: 0 lint findings`
- `blood test .` -> `ok listed=0 picked=60 executed=57 passed=60 failed=0 skipped=0 refused=0 cached=3`
