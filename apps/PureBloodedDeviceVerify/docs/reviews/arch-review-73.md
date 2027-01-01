# Architecture review 73 — battery capability probe (C6 AXP2101, S3 ADC)

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: S3 board lib.blood 130-175; DeviceVerify main.blood parser/A handler/C6 boot/parser test; DeviceVerifyS3 main.blood A handler/S3 boot; DeviceVerifyS3 README.md; skill SKILL.md.

## Round 1: INCOMPLETE

Three listed ranges missed their targets; corrected line numbers supplied:
- C6 boot battery print at DeviceVerify main.blood:2164-2167 (calls board battery_mv, errors map to 0).
- Parser test for A kind 19 at main.blood:2326-2327.
- S3 boot battery print at DeviceVerifyS3 main.blood:445-446.

## Round 2: APPROVE WITH NOTES

- LOW DeviceVerifyS3 README sample showed 8310; fixed to final values battery mv=8316 and A reply mv=8325 ok=1.
- Checked: S3 battery_read_mv error path returns 0; raw-to-mV math fits u64; divider 30000/9945 matches 3.0/0.9945. S3 ok rule 0<mv<12000 reports ADC sample path (bench reads ~8.3V with no battery). C6 A uses AXP2101 battery_mv/percent with ok rule 2500..5000 && pct>=0 (bench no battery -> mv=0 pct=-1 ok=0). S3 handle_uart needs drivers.Adc and verify_task provides drivers.Adc.Esp32.

No open blocker/high/medium/low findings.

Hardware after final flash: S3 boot `battery mv=8316`, A `ack battery mv=8325 ok=1`; C6 boot `battery mv=0`, A `ack battery mv=0 pct=-1 ok=0`; 60 s port stable; 15 s capture 1 banner, 42 status replies each, no panic/WDT/backtrace. Gate: check ok, 483 tests passed, 0 lint findings, esp32s3 and riscv32imac builds ok.
