# Architecture review 10: QMI8658C motion driver

Fresh Haiku 5.5 reviewer (`opencode-go/claude-haiku-5-5#low`) read:
- `motion.blood` 1-83 (full file)

Verdict: APPROVE WITH NOTES (no blocker/high/medium).
- Register values confirmed: CTRL1 0x40 (auto-inc, little-endian); CTRL2 0x23
  (±8g, 896.8 Hz); CTRL3 0x53 (±512 dps); CTRL7 0x03 (enable both);
  WHO_AM_I 0x05.
- Decode test vectors checked: 1024/-1024/4095 and 64/-64/384.
- Low note: mixed drivers.read_reg/write_reg and drivers.I2c.write_read styles
  is existing platform convention (free helper for 1-byte register ops,
  service method for burst); accepted.
- Info: little-endian wrap sign conversion verified.

Hardware diagnostic on ESP32-C6 V2:
- `who=5`, `init=1`, 40 reads: `ax~625 ay~-178 az~-4040` raw (~1g on Z),
  gyro readings consistent with small bias.
- Checks: test 13/13 passed, check ok, lint 0.
