# st77916 interface

Status: done (package `st77916`, namespace `st77916`). Pure Blood, `caps: []`,
depends on `drivers.LcdPanel` and `runtime.Time` service interfaces. Holds the
ST77916 QSPI panel protocol and vendor V2 init table; it does not implement
panel IO hardware (the platform `drivers.LcdPanel` layer owns that).

## API

- Constants: `WIDTH = 360`, `HEIGHT = 360`, `INIT_ENTRIES = 184`,
  `CMD_SWRESET = 0x01`, `CMD_MADCTL = 0x36`, `CMD_COLMOD = 0x3A`, `CMD_CASET = 0x2A`,
  `CMD_RASET = 0x2B`, `CMD_RAMWR = 0x2C`,
  `INIT_HDR: [u32; 184]`, `INIT_DATA: [u8; 211]`.
- `Error { Lcd, InvalidWindow, InvalidPixels, InvalidBuffer }`.
- `tx_param(cfg, cmd, data)` — sends 32-bit QSPI word `(0x02 << 24) | ((cmd & 0xFF) << 8)` with parameters.
- `tx_color(cfg, pixels)` — sends `(0x32 << 24) | (0x2C << 8)` with RGB565 pixels using
  the configured quad color phase.
- `tx_color_dma(cfg, data_addr, bytes, desc_addr)` — sends the same RAMWR color
  command and streams from a DMA-capable buffer through
  `drivers.LcdPanel.tx_color_dma`; rejects zero addresses/bytes or an
  unaligned descriptor address with `InvalidBuffer`.
- `read_reg(cfg, reg) -> [u8; 4]` — `(0x0B << 24) | (reg << 8)` QSPI read.
- `init(cfg) needs { drivers.LcdPanel, runtime.Time }` — SWRESET with 120 ms delay, MADCTL `0x00`, COLMOD
  `0x55`, then the 184-entry vendor sequence (with per-entry delays, ending with sleep-out and display-on).
- `draw_rows(cfg, y0, y1, pixels)` — validates `0 <= y0 < y1 <= 360` and
  `pixels.len() == (y1 - y0) * 360 * 2`, sends CASET `0..359`, RASET
  `y0..y1-1`, and streams the color phase.
- `draw_rows_dma(cfg, y0, y1, data_addr, bytes, desc_addr)` — same window
  validation and CASET/RASET commands, with `bytes == (y1 - y0) * 360 * 2`,
  streaming via `tx_color_dma` (the driver validates DMA memory alignment and
  region bounds). Fails `InvalidBuffer` for a bad byte count, zero address, or
  a descriptor address not 4-byte aligned.
- `draw_rows_dma_start(cfg, y0, y1, data_addr, bytes, desc_addr) -> drivers.SpiDmaTransfer`
  — same validation and CASET/RASET commands, then `tx_color_dma_start` to
  start the asynchronous DMA and return its state without waiting.
- `wait_idle(cfg) -> bool` — component contract; returns false if the panel
  transport is busy. The board `Display` layer maps false to
  `bsp.BoardError.Timeout`.

`drivers.LcdPanelConfig` must use `cmd_bytes: 4` and `quad_color: true` on the
board. Host tests use a fake `drivers.LcdPanel` layer.
