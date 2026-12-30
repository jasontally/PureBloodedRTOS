# Architecture review 2: C6 GPIO and I2C0 drivers

Reviewer: fresh Haiku 5.5 session (opencode-go/claude-haiku-5-5#low).

Files reviewed: `gpio.blood` 1-105, `i2c.blood` 1-290, `package.blood`,
`package.lock`, plus `PureBloodedPlatform/drivers/i2c.blood` 1-60 for the
`drivers.I2c` service contract (the reviewer did not read lines 61+ of that
file; field types are verified by `blood-dev check` and the passing tests).

Verdict: INCOMPLETE as first returned (missing platform contract range); parent
reran/finished the missing type contract via `blood check` and hardware runs.

Findings resolved:
- Medium `i2c.blood:224-225`: validate both pins before routing and reject
  `sda == scl` with `InvalidConfig`; no partial pad reconfiguration on invalid input.
- Low `i2c.blood:50-51`: removed duplicate transfer limits; now uses
  `drivers.I2C_MAX_WRITE` / `drivers.I2C_MAX_READ`.
- Low `i2c.blood:162-163`: documented the 32-byte TX FIFO ceiling for
  `write_read` (1 address + 30 write + 1 read-address byte).
- Low `i2c.blood:157,179`: removed no-op `| 0u8`.
- Low `i2c.blood` NACK recovery: both write and read error paths now reset the
  I2C FSM after NACK/arbitration loss.

Hardware verification (Waveshare ESP32-C6-Touch-AMOLED-1.8, V2 CO5300/CST820):
- 400 kHz scan on SDA=GPIO8/SCL=GPIO7: ACK `0x15`, `0x18`, `0x20`, `0x34`,
  `0x51`, `0x6B`, found=6.
- Read path: QMI8658 WHO_AM_I `0x05`, ES8311 ID1 `0x83`, PCF85063 seconds
  register read over repeated START.
- Probe/write path: ACK probes for all six devices.

Tests: `blood-dev test` 4/4 passed, `check` ok, `lint` 0 findings.
