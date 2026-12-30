# drivers architecture review 5

Reviewer: opencode-go/claude-haiku-5-5#low (independent review subagent)
Scope: SPI/LCD GDMA display path (`drivers/dma.blood` new, `drivers/spi.blood`,
`drivers/lcd.blood`, `drivers/i2s.blood` shared-GDMA refactor,
`drivers/drivers_tests.blood`, `drivers/docs/interface.md`).

## Verdict: APPROVE WITH NOTES

Initial review returned REQUEST CHANGES with two High findings (timeout abort
left SPI/GDMA active; PSRAM cache line size assumed 16 B) and Medium/Low
findings. Fixes were applied and re-reviewed as APPROVE WITH NOTES with no
blocker or high findings.

## Changes verified

- New shared GDMA helpers in `dma.blood`; `i2s.blood` refactor produces the
  same descriptor and register writes as before.
- `Spi.write_dma(host, cs, data_addr, bytes, desc_addr, quad)` uses GDMA TX
  channels 2/3 (SPI2/SPI3 peripheral select 0/1), 4092-byte descriptors chained
  up to 8 per 32736-byte SPI user phase, 18-bit `SPI_MS_DATA_BITLEN`, SPI
  `DMA_TX_ENA` + GDMA start before `CMD_USR`, and polls `SPI_TRANS_DONE`
  (`SPI_DMA_INT_RAW` bit 12).
- Timeout cleanup: `spi_dma_abort` stops/resets GDMA out channel, disables SPI
  DMA mode, waits bounded for `CMD_USR` clear, soft-resets the SPI FSM if still
  stalled, and clears interrupts; `CMD_UPDATE` timeout also aborts.
- PSRAM cache writeback reads `EXTMEM_DCACHE_BLOCKSIZE_MODE` and computes the
  configured block size (16/32/64 B), rejects reserved mode 3, aligns range,
  and checks `CACHE_SYNC_SIZE_MAX` before syncing.
- Address validation restricts descriptors and internal buffers to the
  DMA-capable internal range (and the descriptor window to one 1 MiB page for
  the 20-bit OUTLINK_ADDR), PSRAM data to 16-byte-aligned in-range buffers, and
  rejects zero bytes (`InvalidConfig`) in both `Spi.write_dma` and
  `LcdPanel.tx_color_dma`.
- `LcdPanel.tx_color_dma(cfg, cmd, data_addr, bytes, desc_addr)` preserves the
  command phase (CS/DC) and streams color via `Spi.write_dma` (quad when
  configured).
- Tests cover descriptor chain, GDMA/SPI configuration, PSRAM cache sync in
  16-byte and 32-byte cache modes, LCD color DMA, alignment/range/zero-byte
  rejections, transfer timeout abort, and `CMD_UPDATE` timeout abort.

## Remaining Low notes addressed after re-review

- Corrected cache-mode documentation citation to the boot cache configuration.
- Marked the 124 ms/half bench figure as a lease timing estimate and pointed to
  the external verification path for the logged measurement.
- Added a runtime guard that the DMA window stays within one 1 MiB page for the
  20-bit descriptor link address.

## Hardware verification note

Verified on the Waveshare ESP32-S3-Touch-LCD-1.85C under hardware lease with
platform `eeb6c13`, BSP `c71ffbf`, esp32s3 `f5e8712`, and World Flip `26c9586`:
display submit dropped from ~231 ms to **8.0 ms/frame** (top 3.6 ms + bottom
4.3 ms per 129,600-byte half), confirming PSRAM cache writeback and GDMA
descriptor streaming work on silicon. World Flip play throughput rose from
~4 fps to ~32.9 fps (title ~37.4 fps); remaining frame time is PSRAM
framebuffer fill, not display transport. The dedicated timeout fault path was
not exercised on hardware; it remains covered by the register-model tests.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedPlatform` with stable compiler 0.0.23:

- `blood check .` -> `ok: check`
- `blood lint drivers` -> `ok: 0 lint findings`
- `blood test drivers` -> `ok listed=0 picked=13 executed=11 passed=13 failed=0 skipped=0 refused=0 cached=2`
