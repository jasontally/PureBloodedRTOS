# Architecture review 10: verification display uses SPI2 GDMA batches

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Notes: batch loop relies
on even panel height, which verify_task already rejects (`h % 2 != 0` returns
unsupported) so last batch is even and bytes is a 4-byte multiple; DMA window
fit confirmed against gdma.blood (display window 16 KiB, rows start +0x100,
max 16-row batch 16*448*2 = 14336 bytes < 16128 available); per-redraw Vec
allocation accepted (redraws happen on touch/event, not per animation frame).

Changes:
- `main.blood`: add display DMA window constants from
  esp32c6.C6_DISPLAY_DMA_BASE; `copy_dma_rows` packs rendered bytes into DMA
  window words; `draw_screen` streams 16-row batches through
  `bsp.Display.draw_rows_dma`; `safe_draw` propagates soc.Mmio (provided by
  verify_task's esp32c6.Mmio.Live).
- `package.blood`/lock: pins move to Platform 331f32e, BSP 1a5afce, ESP32-C6
  6a8e418 (continuous command+DMA color path fixes black QSPI output).

Evidence:
- Host gates: test 9/9 passed; check ok; lint 0 findings.
- riscv32imac build ok; flashed C6 verification image.
- Camera frame shows DEVICE VERIFY menu (seven tiles and status footer) over
  the GDMA path.
- Serial boot: screen=368x448, mic ok=1, touch_sim ok=1, silent=1,
  flac_sweep=1, rf_bt=38339588 rf_sat=4118284288.
- 60 s gate: bytes=2096, panic=0, port stayed present.
