# drivers architecture review 3

Reviewer: opencode-go/claude-haiku-5-5#low (independent review subagent)
Scope: hardware-verified ESP32-S3 I2C fix (`drivers/i2c.blood`, commits
`e2c70a2` + `4d6cdbf`, and `drivers/drivers_tests.blood`).

## Verdict: APPROVE (after notes)

All findings from the initial review were Medium/Low and are resolved:

| Severity | File:line | Finding | Resolution |
|---|---|---|---|
| Medium | `drivers_tests.blood` | No test asserted `CTR_CLK_EN` bit 8 or matrix-out `OEN_SEL=1`; regression to NACKing config would pass. | Added I2C configure assertions: CTR bit 8 set, matrix out pin 10 == 89 \| (1<<10), pin 11 == 90 \| (1<<10), GPIO_ENABLE write for pin 10 present. |
| Medium | `drivers/docs/reviews/` | No review record for the permanent I2C fix. | This file (`arch-review-3.md`) records the verdict, findings, and gates. |
| Low | `drivers/i2c.blood:228` | Raw matrix-out register write duplicated `soc.gpio` helpers and cleared other fields. | Replaced with `soc.gpio_matrix_out_select(pin, sig.to_u16())` + `soc.gpio_matrix_out_set_oen(pin, .GpioRegister, false)`. |
| Low | `drivers/i2c.blood:224-226` | Comment claimed hardware verification without naming the board/evidence or explaining divergence from IDF helper behavior. | Comment now names the Waveshare ESP32-S3-Touch-LCD-1.85C board (2026-12-26) and explains OEN_SEL=0 NACK vs OEN_SEL=1 + CTR bit 8 ACK. |
| Low | `docs/interface.md:43` | `configure` docs omitted the hardware-verified routing/clock-enable requirement. | Added note for `OEN_SEL=1`/`GPIO_ENABLE_REG` and `CTR_CLK_EN` bit 8. |

Hardware evidence: World Flip leased-board test with release build showed
bit-bang ACK on 0x20 works; hardware I2C NACKs with `OEN_SEL=0` and ACKs with
`OEN_SEL=1` + `CTR_CLK_EN` bit 8 + `GPIO_ENABLE` bits 10/11 set.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedPlatform` with stable compiler 0.0.23:

- `blood check .` -> `ok: check`
- `blood lint drivers` -> `ok: 0 lint findings`
- `blood test drivers` -> `12 passed, 0 failed`
