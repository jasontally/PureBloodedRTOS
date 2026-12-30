# Architecture review 11 — async SPI timeout abort and inactive status guard

Reviewer: `opencode-go/claude-haiku-5-5#low` (follow-up review of arch-review-10 session).
Scope: `drivers/spi.blood` lines 590-635, `drivers/drivers_tests.blood` lines 150-194, `drivers/docs/interface.md` lines 105-129.

## Verdict: APPROVE WITH NOTES (notes applied)

## Change

- `spi_dma_abort_transfer(mut t)` aborts an active asynchronous transfer: stops/resets the GDMA channel, clears SPI DMA status, clears `TRANS_DONE` enable, raises CS, and returns inactive `failed=true` state with `chunk_bytes=0`.
- `spi_dma_clear_status(host)` clears SPI DMA status and `TRANS_DONE` enable for the inactive ISR guard; invalid host is a silent no-op (safe in ISR).
- Tests cover explicit abort (inactive/failed, offset/chunk_bytes zero, interrupt enable cleared, DMA mode off, GDMA link stop set, CS high) and stale-enable clear.
- `spi_dma_irq_step` failure path now also clears `chunk_bytes=0` for consistent inactive state.

## Notes

- Low: step failure path left `chunk_bytes` at failed length while abort zeroed it; aligned step failure to zero.
- Low: abort test lacked offset/chunk_bytes/descriptor-link assertions; added offset/chunk_bytes and GDMA link STOP assertion.

## Finish gate

- `test drivers` -> 15 passed; `check drivers` -> ok; `lint drivers` -> 0 findings.
