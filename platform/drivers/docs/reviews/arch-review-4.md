# drivers architecture review 4

Reviewer: opencode-go/claude-haiku-5-5#low (independent review subagent)
Scope: hardware-verified ESP32-S3 I2C NACK/END fix (`drivers/i2c.blood`,
commits `c57ac83` + `7e283e3`; tests in `drivers/drivers_tests.blood`).

## Verdict: APPROVE (with notes)

Hardware evidence from World Flip board lease:
- present address 0x40: STOP done=1, SR=0x6600c001, INT_RAW=0x8291 (bit10=0 ACK)
- absent address 0x66: STOP done=1, SR=0x6600c000, INT_RAW=0x8691 (bit10=1 NACK)

Changes verified:
- STOP is the last command; `last` waits on STOP DONE; trailing END removed
  (ESP32-S3 does not define `SOC_I2C_STOP_INDEPENDENT`).
- NACK detection uses `INT_RAW` bit 10 (`nack_int_raw`), not `SR.RESP_REC`
  (S3 SR bit0 is 1 on ACK and 0 on NACK, opposite of the header comment).
- `SR_RESP_REC` and `CMD_END` removed; no remaining references.

Remaining Low notes (no action required):
- Some unused `REG_*`/`SR_TXFIFO_CNT_*` constants remain for future cleanup.
- Write path relies on `i2c_prepare` FSM reset if `SR_BUS_BUSY` is set on the
  next transfer; add an explicit post-STOP idle check if intermittent failures
  appear.

Test added: `drivers_tests.blood` now pokes `INT_RAW` bit 10 and asserts
`I2c.probe` returns false (NACK), in addition to existing ACK/timeout tests.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedPlatform` with stable compiler 0.0.23:

- `blood check .` -> `ok: check`
- `blood lint drivers` -> `ok: 0 lint findings`
- `blood test drivers` -> `12 passed, 0 failed`
