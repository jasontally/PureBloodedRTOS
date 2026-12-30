# drivers architecture review 1

Reviewer: opencode-go/claude-haiku-5-5#low (independent review subagent)
Scope: `drivers/` package (`gpio.blood`, `i2c.blood`, `spi.blood`, `lcd.blood`,
`ledc.blood`, `adc.blood`, `timer.blood`, `i2s.blood`, `usb_serial.blood`,
`drivers_tests.blood`, `docs/interface.md`).

## Round 1 verdict: CHANGES REQUESTED

| Severity | File:line | Finding | Resolution |
|---|---|---|---|
| High | `spi.blood:382-383` | Reviewer thought `out_edge` should follow CPHA (Mode1/3). | **Withdrawn in Round 2.** Verified against `esp_hal_gpspi/esp32s3/include/hal/spi_ll.h:589-605`: Mode0/1/2/3 = out_edge 0/1/1/0. Current `Mode1 \| Mode2` matches IDF; added per-mode test for USER bit 9 and MISC bit 29. |
| High | `spi.blood:296-349,350-385` | `spi_reg` returns 0 for invalid host; public `write`/`read`/`write_command`/`read_command` did not validate host before MMIO. | Added host validation in all public Spi entry points (`fail .InvalidHost`); tests cover invalid-host write and read. |
| Medium | `i2c.blood:392,428,286` | `i2c_xfer_write(...) ?? false` mapped `Timeout` to `Nack`. | `i2c_xfer_write` now returns `Result<bool, I2cError>` and propagates `Timeout`; `write` fails `Nack` only on ACK failure. Added mock-stall test expecting `Timeout`. |
| Medium | `i2c.blood:325-331,340-345` | `probe` returned `false` on timeout instead of `Timeout`. | `probe` propagates `Timeout` and returns `false` only on NACK; documented in `docs/interface.md`; test added. |
| Medium | `drivers_tests.blood:273-300` | SPI tests missed mode bits and invalid-host write/read. | Added per-mode clock mode assertions, and invalid-host write/read tests. |
| Medium | `drivers_tests.blood:75-103` | Mock `simulate_write` encoded unstated protocol assumptions. | Added comment naming the three assumptions (I2C COMD_DONE, SPI CMD_UPDATE/USR self-clear, ADC DONE_SAR) and their register-header source. Hardware completion timing remains an on-target test item. |
| Low | `lcd.blood:77,84,93,102,109,164` | `try`/`catch` lost transport error class. | `LcdError` is now `Spi(SpiError)`, `Gpio(GpioError)`, `InvalidConfig`; helper returns preserve the underlying error. |
| Low | `lcd.blood:170-171` | `wait_idle` doc thin. | `docs/interface.md` states true means valid config and no pending polled transfer; false for invalid config. |
| Low | `usb_serial.blood:28-33` | EP1 register/status constants were public. | Made `priv`. |
| Low | `usb_serial.blood` | Unused `UsbSerialError`. | Removed. |
| Low | `i2c.blood:91-114` | Unused `i2c_finish`. | Deleted. |
| Nit | `ledc.blood:98` | Inaccurate comment on `ledc_timer_conf`. | Reworded. Also stopped preserving timer reset/pause bits when configuring so timer starts unreset. |
| Nit | `timer.blood:116` | Comment claimed divider 65536 rejected, code encodes it as 0. | Removed misleading comment; encoding documented in `hw_timer_config_word`. |
| Unverified | `spi.blood`, `i2s.blood`, `timer.blood`, `ledc.blood`, `adc.blood`, `gpio.blood` | Header pass for findings #14-19. | Verified against `spi_reg.h`/`spi_ll.h`, `i2s_reg.h`, `gdma_reg.h`/`gdma_ll.h`, `i2s_periph.c`, `timer_group_reg.h`, `ledc_reg.h`, `gpio_sig_map.h`, `sens_reg.h`, `apb_saradc_reg.h`, and `soc/gpio.blood` (soc review). |

## Round 2 verdict: APPROVE

Reviewer confirmed Finding #1 was wrong (table in `spi_ll.h:589-605`
matches `Mode1 | Mode2`), withdrew it, and approved with no blocker, high, or
medium findings remaining. Remaining notes:

- Record this verdict in `drivers/docs/reviews/arch-review-1.md` — done here.
- Mock completion bits are documented as polled-protocol assumptions; real
  hardware completion timing still needs an on-target check before hardware
  claims.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedPlatform` with stable compiler 0.0.23
(workspace root now contains only soc/runtime/drivers/boot):

- `blood check .` -> `ok: check`
- `blood lint drivers` -> `ok: 0 lint findings`
- `blood test drivers` -> `11 passed, 0 failed` (new i2c timeout test, SPI
  four-mode test, SPI invalid-host tests)
