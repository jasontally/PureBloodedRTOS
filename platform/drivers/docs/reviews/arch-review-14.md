# Architecture review 14 — SAR ADC clock gate

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh review subagent).

## Verdict: APPROVE WITH NOTES (no blocker/high/medium findings)

The ESP32-S3 RTC oneshot SAR ADC timed out (~90 ms, returning 0) because
`SENS_SAR_PERI_CLK_GATE_CONF.saradc_clk_en` (bit 30 at offset `0x104`) was never
set. `adc_power_on` now read-modify-writes that bit after the SENS power write.
Hardware probe dropped `read_raw` from ~90 ms timeout to ~108 us with a valid
sample; `drivers/drivers_tests.blood` passes 15/15.

Findings:
- Low `drivers/adc.blood:154-155`: clock gate stays enabled for service lifetime; intended.
- Low `drivers/adc.blood:1-6`: header comment remains accurate.

Files/ranges read:
- `/Users/jtally/.blood/default/share/skill/SKILL.md`: 1-219
- `drivers/adc.blood`: 1-201
- `drivers/adc.blood` diff hunks at 70-73, 83-87, 147-154
- ESP-IDF `sens_reg.h`: 1407, 1414-1419 (reference only)
