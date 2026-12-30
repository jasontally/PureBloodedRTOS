# Architecture review 10 — asynchronous SPI DMA continuation for display overlap

Reviewer: `opencode-go/claude-haiku-5-5#low` (two independent review subagents).
Scope A: `drivers/spi.blood` 1-115, 430-740, `drivers/drivers_tests.blood` 105-170, 480-579.
Scope B: `drivers/lcd.blood` 35-60, 115-135, 180-220, `drivers/docs/interface.md` 60-145, `drivers/drivers_tests.blood` 577-625.

## Verdict: APPROVE WITH NOTES (notes addressed; no blocker/high/medium findings)

## Change

Old ESP-IDF `esp_lcd` SPI color transfer split a 129600-byte half frame into four 32736-byte SPI user phases (MS_DLEN is 18 bits) and chained them with SPI completion interrupts, letting the bottom half run while the CPU returned to the game loop and waited only before the next render. The new API matches that structure:

- `SpiDmaTransfer` state and `spi_dma_idle()`.
- `Spi.write_dma_begin(host, cs, data_addr, bytes, desc_addr, quad)` validates, writes back the whole PSRAM range once, drives CS low, programs/starts chunk 0, enables `SPI_DMA_INT_ENA.TRANS_DONE`, starts `CMD_USR`, and returns active state.
- `drivers.spi_dma_irq_step(mut t)` runs in the caller's SPI transfer-done handler: clears `TRANS_DONE`, starts the next chunk while CS stays low, and on the last chunk sets `DMA_CONF=0`, clears interrupt enable/raw/GDMA interrupt, raises CS, and sets `active=false`; a failed next chunk aborts, cleans up, raises CS, and sets `failed=true`.
- `LcdPanel.tx_color_dma_start` sends the 4-byte command, starts the DMA with panel CS, and returns the active state; command/start failures raise CS.
- The sync `Spi.write_dma` loop was refactored to share `spi_dma_writeback` and `spi_dma_prepare_chunk`; existing register/descriptor/timeout assertions still pass.
- The driver installs no interrupt: the application routes the `SPI2`/`SPI3` level source (21/22; ESP32-S3 has no separate DMA IRQ source) to a free CPU IRQ (World Flip uses CPU IRQ 18, level 1), stores the state in a pinned root, and calls the step function with `soc.Mmio` provided. This mirrors the old callback/GDMA ISR ownership while keeping hardware sequencing in Platform.

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| Low | `drivers/lcd.blood:196-207` | Cleanup `lcd_cs(false)?` error can replace the original command/begin error, matching existing `tx_color_dma`. | Kept for consistency with existing sync path; recorded. |
| Low | `drivers/lcd.blood:202` | `lcd_cs(true)` already drove CS low and begin drives it low again; harmless. | Confirmed in `spi.blood`: `spi_cs_low` only writes the pin low; no toggle. |
| Low | `drivers/drivers_tests.blood` lcd test | No `bytes == 0` case for `tx_color_dma_start`. | Added `zero_start` assertion. |
| Low | `drivers/drivers_tests.blood` async test | No failure path for `spi_dma_irq_step`. | Added test forcing `CMD_UPDATE` stall on the second chunk; asserts `active=false`, `failed=true`, interrupt enable cleared, DMA mode off, CS high. |
| Low | `drivers/spi.blood:585` | Error path calls `spi_dma_abort`, which can poll ~20,000 register reads in the ISR. | Documented in `interface.md`; bounded and error-only. |

## Register verification

Checked against ESP-IDF `soc/esp32s3/register/soc/spi_reg.h`: `SPI_CMD` 0x00 (USR/UPDATE), `MS_DLEN` 0x1C, `DMA_CONF` 0x30, `DMA_INT_ENA` 0x34 bit 12, `DMA_INT_CLR` 0x38 bit 12, `DMA_INT_RAW` 0x3C bit 12, TX enable bit 28. `SPI_DMA_CHUNK_BYTES=32736` fits 18-bit bit length.

## Finish gate at approval

- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev test drivers` -> 15 passed
- `check drivers` -> ok; `lint drivers` -> 0 findings
