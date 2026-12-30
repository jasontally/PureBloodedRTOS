# Architecture review 8 — release GDMA module reset in gdma_enable

Reviewer: `opencode-go/claude-haiku-5-5#low` (independent review subagent).
Scope: `drivers/dma.blood` whole file, `drivers/drivers_tests.blood` lines 565-675, `drivers/docs/interface.md` lines 143-200.

## Verdict: APPROVE WITH NOTES (no open findings)

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| High (hardware audit) | `drivers/dma.blood` `gdma_enable` | `SYSTEM_PERIP_RST_EN1.DMA_RST` resets asserted on ESP32-S3 (read 0x1CA on hardware). Writes to GDMA channel 1 and `GDMA_MISC_CONF` read back 0, so I2S TX never completed and audio logged `audio write timeout` every chunk. ESP-IDF `gdma_ll_reset_register` clears the bit in the module init path. | `gdma_enable()` calls `soc.periph_reset_release(.Dma)` (clear, not pulse, so a concurrent SPI display channel is not reset) after enabling the bus clock and before setting `GDMA_MISC_CONF.CLK_EN`. |
| Low | `drivers/drivers_tests.blood:591-595` | Initial test poked only `0x40`, so it did not show unrelated reset bits survive. | Poke `0x41`; assert `0x01` remains and DMA bit clears. |
| Low | `drivers/dma.blood:45` | `periph_reset_release` is a read-modify-write of shared `SYSTEM_PERIP_RST_EN1`; concurrent reset-path updates on another core could be lost. | Not concurrent today: reset pulses run during single-core boot/init on core 0 before tasks start; after boot only `gdma_enable()` touches this register (audio on core 1), and SPI display configure is done before tasks. Documented as a future risk if another core starts pulsing `.Dma` resets at runtime. |

## Hardware diagnostic

Instrumented World Flip audio task on the Waveshare board: `SYSTEM_PERIP_CLK_EN1=0x644` (DMA clock on), `SYSTEM_PERIP_RST_EN1=0x1CA` (bit 6 set), `GDMA_MISC_CONF=0`, `GDMA_OUT_CONF0_CH1=0`, direct writes read back 0, `I2S1_TX_CONF=0x88004` (START set). Clearing bit 6 made `GDMA_MISC_CONF` read `0x10` and `GDMA_OUT_CONF0_CH1` read `0x38`; with the diag clearing the bit inside the first timeout, audio completed the first chunk after one timeout and logged zero further timeouts in 3 s.

## Finish gate at approval

- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev test drivers` -> 13 passed
- `check drivers` -> ok; `lint drivers` -> 0 findings


## Hardware verification after fix (2026-12-27)

World Flip rebuilt with Platform `0fe5b6c`, BSP `31c6e8d`, ESP32S3 `b795869`, RTOS `4badd20` and flashed at 0x0. Fresh reset capture (4 s idle) then `order 1` gameplay (6 s): `audio write timeout` = 0, `audio write error` = 0, `display submit failed` = 0, `boots` = 1, `cpu240=1`, title ~58.2 fps, play order 1 ~41.3 fps (before the fix audio could not complete a GDMA transfer).
