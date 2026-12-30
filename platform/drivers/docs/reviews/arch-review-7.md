# Architecture review 7 — GDMA shared reset and I2S TX restart

Reviewer: `opencode-go/claude-haiku-5-5#low` (independent review subagents, two rounds).
Scope: `drivers/dma.blood`, `drivers/i2s.blood` lines 280-330 and 400-470, `drivers/drivers_tests.blood` lines 565-670, `drivers/docs/interface.md` I2s section.

## Verdict: APPROVE (no open findings)

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| High (pre-review audit) | `drivers/dma.blood` `gdma_enable` | Every transfer pulsed the shared GDMA module reset, which could corrupt concurrent I2S audio or SPI display DMA on the other core; ESP-IDF resets only the selected channel. | Removed module reset; both `spi_exec_dma` and `i2s_start_tx_raw` already reset only their channel via `GDMA_OUT_CONF0` bit 0. |
| High (pre-review audit) | `drivers/i2s.blood` `i2s_start_tx_raw` | After `stop_tx` cleared `CONF_START`, later transfers never restarted I2S TX; start also skipped ESP-IDF TX module/FIFO reset and `UPDATE` sequence, causing continuous audio timeouts. | Start now resets TX module/FIFO, starts GDMA descriptor, sets/waits `CONF_UPDATE`, then sets `CONF_START`; timeout path stops cleanly. |
| Medium | `drivers/i2s.blood` configure | IDF has a small-division-first workaround when writing the fractional clock divider. | TX/RX configure writes div_num=2 and neutral coefficients before the target divider, matching `i2s_ll_tx_set_raw_clk_div`. |
| Medium | `drivers/dma.blood:43` | `gdma_enable` wrote all of `GDMA_MISC_CONF`, clearing unrelated bits while another channel was active. | Changed to `soc.reg_set_bits(..., GDMA_CLK_EN)`. Test pokes `0x20` and asserts `0x30` after `start_tx`. |
| Low | `drivers/drivers_tests.blood` | Restart path and MISC_CONF preservation were untested. | Added restart-after-stop assertion and MISC_CONF preservation assertion. |

## Review rounds

- Round 1: platform chunk APPROVE WITH NOTES (MISC_CONF bit write, untested preservation).
- Round 2: APPROVE WITH NOTES after `reg_set_bits`; test tightened from `0x30` to poke `0x20`/assert `0x30`.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedPlatform`:

- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev test drivers soc` -> drivers 13 passed; soc 11 passed
- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev check drivers soc` -> ok
- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev lint drivers soc` -> 0 findings


## Hardware verification (2026-12-27)

World Flip built against Platform `1cdef85`, BSP `83a702b`, ESP32S3 `fb9c425`, RTOS `4badd20` booted stably on hardware: title ~58.2 fps, play order 1 ~41.5 fps. Correction (2026-12-27): the initial capture started after boot and missed `audio write timeout` lines; the audio task actually logged its capped 3 timeouts from startup because `SYSTEM_PERIP_RST_EN1.DMA_RST` stayed asserted and blocked GDMA channel-1 writes. That root cause and fix are in `arch-review-8.md` (Platform `0fe5b6c`). After the fix, a fresh boot capture plus gameplay shows zero `audio write timeout`, zero `audio write error`, and zero `display submit failed` from the first log onward. The attempted IRAM annotations in `soc/mmio.blood` and `soc/clock.blood` were reverted in `1cdef85` after a PSRAM boot hang; driver fixes in `5b2eb4f` remain.
