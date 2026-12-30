# Architecture review 13 — I2S PCM companding bypass bit

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh read-only review subagent, two follow-up rounds to finish call-site reads).
Scope (line ranges read):
- `drivers/i2s.blood`: 170-289, 340-395, 433-460, 540-620, 620-628
- `drivers/drivers_tests.blood`: 285-319
- `/Users/jtally/.blood/default/share/skill/SKILL.md`: 1-219

## Verdict: APPROVE WITH NOTES (no blocker/high/medium findings)

`i2s_slot_conf0` is written as a whole register to TX_CONF/RX_CONF after a
peripheral reset. Bit 12 (`tx_pcm_bypass`/`rx_pcm_bypass`) has hardware reset
value 1; clearing it enables A-law PCM companding. The change adds
`CONF_PCM_BYPASS = 1u32 << 12u32` and ORs it into `i2s_slot_conf0`, with a unit
test assertion. The reviewer confirmed the reset/update/start paths use
set/clear bit operations and preserve bit 12, and the only whole-register write
is `configure_tx` through `i2s_slot_conf0`.

Hardware validation (Blood demo, ESP32-S3 board): before the fix, a 440 Hz
triangle test burst produced broadband noise (dominant ~1.5-2.4 kHz, zero
crossings ~4900/s). With TX_CONF bit 12 restored, the burst showed a 440 Hz
fundamental with triangle odd harmonics (1320/2200 Hz), and the real Crimson
Synth produced tonal audio instead of static.

## Low findings (documented, not blocking)

- Low (`drivers/i2s.blood`:183-185): the comment stating the bit 12 reset value
  is 1 does not cite a TRM section. Hardware readback of TX_CONF after
  peripheral reset was 0xB200 (bit 12 set), corroborating the value.
- Low (`drivers/i2s.blood`:356-391, 433-460): start paths depend on
  `configure_tx` having run first; if run without it, the hardware reset value
  of bit 12 is still 1.

## Finish gate

- `blood test drivers/drivers_tests.blood`: ok listed=0 picked=15 executed=15 passed=15 failed=0 skipped=0 refused=0
- `blood check drivers/`: ok: check
- `blood lint drivers/`: ok: 0 lint findings
