# soc architecture review 1

Reviewer: opencode-go/claude-haiku-5-5#low (independent review agent)
Scope: `soc/` package initial implementation (`memmap.blood`, `mmio.blood`,
`clock.blood`, `cache.blood`, `interrupt.blood`, `gpio.blood`,
`soc_tests.blood`, `docs/interface.md`).

## Round 1 verdict: CHANGES REQUESTED

| Severity | Finding | Resolution |
|---|---|---|
| High | `clock.blood:31-32` duplicate `RESET_CAUSE_BROWN_OUT = 0x01` collided with `RESET_CAUSE_POWER_ON`. | Confirmed ESP-IDF `reset_reasons.h` assigns `0x01` to both chip power-on and chip brown-out (hardware aliases). Removed the duplicate constant; documented `RESET_CAUSE_POWER_ON` covers both, kept `RESET_CAUSE_SYS_BROWN_OUT = 0x0F`; added distinct-cause and decode assertions in tests. |
| Medium | `docs/interface.md:14-28` live MMIO snippet called `std.hw` APIs absent from stable 0.0.23. | Replaced snippet with prose: live `soc.Mmio` layer is supplied by the ESP32-S3 integration using target-branch volatile primitives; stable lacks `std.hw`; host tests use a mock `Mmio`. |
| Low | `cache.blood:28-33` cache sync op bits unverified. | Verified against ESP-IDF `extmem_reg.h` (`DCACHE_INVALIDATE_ENA` bit 0, `WRITEBACK_ENA` bit 1, `CLEAN_ENA` bit 2, `SYNC_DONE` bit 3; `ICACHE_INVALIDATE_ENA` bit 0, `SYNC_DONE` bit 1); added source comment. |
| Low | `interrupt.blood:32-129` later source numbers unverified. | Verified against ESP-IDF `interrupts.h` (FROM_CPU 79-82, ASSIST_DEBUG 83, USB_SERIAL_JTAG 96, PERI_BACKUP 97, DMA_EXTMEM_REJECT 98, max 99); added source comment. |

Additional self-review fixes in the same pass:
- Moved `Mmio.Ram`/`Mmio.RamControl` out of production `mmio.blood` into
  `soc_tests.blood` as a private test-only layer, keeping production `soc`
  free of heap/state and `std.sync` use.
- `gpio_matrix_out_connect_gpio` now writes `SIG_GPIO_OUT_IDX | OEN_SEL(1)`
  so `GPIO_ENABLE_REG` controls output enable; test expects `0x500`.

## Round 2 verdict: APPROVE WITH NOTES

No blocker or high findings remained. Low notes applied:
- Used `1u32 << FIELD_GPIO_FUNC_OEN_SEL.shift` instead of `mask << shift` for
  readability in `gpio_matrix_out_connect_gpio`.
- Documented that `gpio_matrix_out_connect_gpio` writes the whole matrix-out
  register and clears its other fields.

## Finish gate at approval

- `blood check .` -> ok: check
- `blood lint soc` -> ok: 0 lint findings
- `blood test soc` -> ok: 11 passed, 0 failed
- `BLOOD_STD_STORE=/tmp/stdstore-new /tmp/blood-dev check .` -> ok: check
