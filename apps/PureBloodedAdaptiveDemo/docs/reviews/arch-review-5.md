# Architecture review 5: C6 demo uses SPI2 GDMA display transport

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low note: runner
repeated the display DMA window literal instead of the C6 owner constant
(fixed to `esp32c6.C6_DISPLAY_DMA_BASE` with owner comment).

Changes:
- `PureBloodedAdaptiveDemo/main.blood`: replaces polled 2-row display draws
  with 16-row (11776-byte) GDMA batches written into the reserved display DMA
  window (descriptor buffer at `C6_DISPLAY_DMA_BASE`, rows at +0x100) and sent
  via `bsp.Display.draw_rows_dma`. Core frame hashes stay identical.
- Package pins: BSP cd0e7d3967e3f9300845005ad0a4d46c0f694de2 (C6 board
  `draw_rows_dma` delegation), ESP32-C6 7a79f2085cb4a8be2000ff25e645b2a158af659a
  (SPI2 GDMA transport, display DMA window). `package.lock` refreshed (10
  verified deps).

Evidence:
- `blood-dev-new test --frozen`: 2/2 passed; check ok; lint 0 findings.
- riscv32imac build ok: text 154924, data 8, bss 384.
- Flashed at 0x100000; serial frames match polled hashes (frame 10
  hash=25240, frame 60 hash=59257) at 94-109 ms/frame (~9.5 fps), up from
  ~243-250 ms/frame (~4 fps).
- 60 s gate: port stayed present, 0 panic/WDT/backtrace matches, 1657 bytes
  of frame output (frame 750 reached).
