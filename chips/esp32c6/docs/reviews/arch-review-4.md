# Architecture review 4: CST820 touch and AXP2101 power layer

Reviewer: fresh Haiku 5.5 session (opencode-go/claude-haiku-5-5#low).

Files read: `touch.blood` 1-102, `power.blood` 1-121, README lines 1-32.
Verdict: APPROVE WITH NOTES.

Findings resolved:
- Low `power.blood:41-42`: masked charge-state bits with `& 0x03u8`.
- Low `power.blood:58-61,67-72`: documented that init disables PMIC IRQs and
  clears latched status (board polls status instead).
- Low `touch.blood:67`: documented `Report.points` is 0/1 single-touch, masked
  to four bits.

Hardware verification (ESP32-C6 V2 board, I2C0 400 kHz):
- CST820 chip ID `0xB7`, init ok, idle report `points=0 x=0 y=0`.
- AXP2101 chip ID `0x4A`, `adc_ctrl=0x1D`, vbus present, no battery,
  system `3733 mV`, vbus `5248 mV`, percent `-1`.
- Note: AXP2101 ADC reads can be zero briefly after enabling; callers delay
  ~500 ms before reading.

Tests: `blood-dev test` 9/9 passed, check ok, lint 0.
