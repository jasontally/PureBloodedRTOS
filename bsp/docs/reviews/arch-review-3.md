# Architecture review 3 — async Display DMA start across BSP layers

Reviewers: `opencode-go/claude-haiku-5-5#low` (three independent review subagents).
Scope: `bsp/package.blood`, `bsp/lib.blood` Display service, `components/st77916/lib.blood` draw_rows_dma_start, board `display.blood`, docs and fake test layers.

## Verdict: APPROVE WITH NOTES (notes fixed; no blocker/high/medium open)

## Change

- `bsp` package gains a type-only dependency on Platform `drivers` for `drivers.SpiDmaTransfer`.
- `bsp.Display.draw_rows_dma_start(y0, y1, data_addr, bytes, desc_addr) -> drivers.SpiDmaTransfer fails { BoardError }` starts the window/command and continuous color DMA without waiting.
- `st77916.draw_rows_dma_start` validates rows/bytes/addresses, sends CASET/RASET, builds the same RAMWR word as `draw_rows_dma`, and returns `drivers.LcdPanel.tx_color_dma_start` state (errors mapped to `Error.Lcd`).
- Board `Display.draw_rows_dma_start` forwards the state with the same error mapping as `draw_rows_dma`.
- Existing synchronous `draw_rows_dma` / `wait_idle` unchanged; `wait_idle` doc now says synchronous transfer. The new async caller must keep framebuffer/descriptor regions unchanged until `active` is false and wait before starting another draw/reusing them.
- Fake SBI/LCD layers implement the new methods for host tests; no BSP test calls the async path yet (Platform drivers tests cover the state machine).

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| Medium (docs) | `bsp/lib.blood:209-210` | `wait_idle` doc still implied all transfers; docs said synchronous. | Changed lib doc to "last synchronous transfer", matching `bsp/docs/interface.md`. |
| Low (docs) | `bsp/docs/interface.md:22` | "wait `spi_dma_irq_step`" wording. | Changed to "drive". |
| Low (docs) | board `docs/interface.md:48-51` | Did not state buffer lifetime and wait-before-next-draw rules. | Added both rules. |
| Low | board `board_tests.blood:592` | Fake parameter `_cfg` was used. | Renamed to `cfg`. |
| Note | `st77916/lib.blood:175-178` | Failed `tx_color_dma_start` leaves the new RASET/CASET window selected. | Accepted; window is reset by the next valid draw and docs make no stronger promise. |
| Note | `st77916/lib.blood:176` | Reviewer did not cross-check RAMWR word with sync functions. | Confirmed same `OPCODE_COLOR | (CMD_RAMWR << 8)` encoding as `draw_rows_dma`. |

## Finish gate at approval

- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev test bsp components/cst816 components/st77916 boards/waveshare_esp32s3_touch_lcd_1_85c` -> 15 passed
- `check` same scope -> ok; `lint` -> 0 findings
