# ESP32-S3 Blood demo performance profile and interface audit

Date: 2026-12-28. Final numbers are on Blood 0.0.26 (`pureblooded-target` fork
branch) with the zero-FFI `runtime.Memory` / `std.mem.OwnedMemory` memory path.
Recent wins include the column-major water compositor, clamp-free blend fast
path, overlapped asynchronous display DMA, and dirty-tile background restore.

## Hardware results (Waveshare ESP32-S3 touch LCD 1.85C, 240 MHz)

Profiler values are printed every 60 frames by `app_step` (average over the
window). The current column is the final unmuted clean image (10 s capture; audio and
display active). Earlier bench figures were taken with a temporary startup mute
that was not committed.

| Metric | Initial | Prior commit | Current |
|---|---:|---:|---:|
| FPS at f=60 | 24.5-25.4 | 35.8 | 49.4 |
| FPS at f=120..180 | 23.3-24.8 | 31.6-34.2 | 47.1 / 42.8 |
| `render` | 29.1-35.8 ms | 20.6-24.7 ms | 16.1-20.5 ms |
| `wait` (display) | — | 0.1 ms | 0.2-0.3 ms |
| `submit` | 4.7-4.8 ms | 4.8 ms | 1.3-1.5 ms |
| Frame total | 39.4-42.9 ms | 27.8-31.6 ms | 20.2-24.8 ms |
| Battery poll | 90.1 ms timeout, `bat=0` | 0.1 ms, `bat≈8277 mV` | 0.1 ms, `bat≈8289 mV` |

Prior `render` included the synchronous top-half display DMA. Current
`panel_tx_color` starts DMA and `display_wait` waits for completion, so `render`
excludes display waits and `wait`/`submit` report them separately.

The deterministic frame hashes at f=60/120/180 are unchanged:
`18217 / 58251 / 12469`. Earlier verification also matched f=240/300:
`57354 / 8713`.

## Stage profile after changes (typical, us/frame)

Part 0: top 45, update_scene 1400-1600, background restore with dirty tiles
(replaces the former 1600-2000 us full-row restore), drips 600-1300, splashes
55-130, motes 300-510, game 30.

Part 1: background 400, render_water (palette/light-field copy + 90x39 water
blocks) 6800-7350, draw_surface 1750-2050, rings 780-1175, drips 220-370,
splashes 140-560, motes 330-400, HUD 1450-1700.

## Changes made

- Static sky/eclipse rows 70..203 are cached once per mode in PSRAM (`bg`
  slice) and restored instead of re-rendering every frame; `render_bg_part`
  still renders the complete static background including rows above the wave
  crest.
- Background rows 70..179 use a 161-bit dirty-tile bitmap (16x16 tiles, 7 tile
  rows x 23 tile columns) in the free state gap at `P_TILE_BASE`. Part-0
  foreground drawers mark touched tiles; part 0 restores only marked tiles from
  `bg`, then clears the bitmap. This saved about 1.2 ms render time
  (20.6-21.1 -> 19.1-19.9 ms with sync display).
- Display DMA is asynchronous. `panel_tx_color` starts a chunked DMA transfer
  (`tx_color_dma_start`) and stores `SpiDmaTransfer` in the pinned `BspState`;
  the SPI2 transfer-done ISR advances chunks with `spi_dma_irq_step`, and
  `display_wait` waits for completion (bounded ~200 ms abort on timeout). The
  app pipeline overlaps top-half DMA with part-1 rendering and bottom-half DMA
  with the next frame's part-0 rendering. Combined with dirty tiles, the frame
  total dropped from 27.8-31.6 ms to 21.5-22.9 ms (about 4.8 ms display saving).
- `runtime.Memory` (PureBloodedPlatform) and `std.mem.OwnedMemory`
  (Blood `pureblooded-target` branch) replace the four `std.ffi.ForeignBuf`
  slices. The root builds a six-region `std.mem.MemoryMap` (framebuffer plus
  five heap allocations), provides `std.mem.AddressedMemory.Regions` and
  `runtime.Memory.Live`, and opens four owned handles into the pinned
  `MemSlices` root. `blood/package.blood` has no `ffi: Ffi {}`; firmware uses no
  `std.Unsafe` or `ForeignBuf`.
- The game task stack is 3840 words (15 KiB). The 32 KiB static heap also holds
  task control blocks, pinned roots and queue growth; 4096 words left too little
  after adding the four owned-memory root handles and the UI queue's first
  allocation trapped while holding the kernel lock. Measured high-water marks
  at f=60..300: game 2120 unused of 3840 words (1720 used, about 6.9 KiB), audio
  768 unused of 2048 words (1280 used, about 5.1 KiB).
- `render_water` walks each 2-pixel column down all 42 water rows. Column
  constants (surface row, pixel x, light-field interpolation, noise phase) stay
  in registers and row constants advance incrementally, replacing 3780 repeated
  multiplies. Direct framebuffer writes are proved in bounds by
  `requires fb.len() >= 64800`, so the old row line buffer and four row copies
  per row are gone. This cut about 0.8-1.3 ms of frame time; the function body
  shrank to about 1.45 KiB. Water frame hashes stayed unchanged.
- `blend_px565` skips the three channel clamps when `a <= 256` (interpolation
  stays between the endpoint channels); `a > 256` keeps the clamped path so
  callers that intentionally overshoot do not change. This saved roughly
  0.2-0.4 ms.
- A row-buffered `draw_alpha_mask` (HUD mode label) was benchmarked and
  reverted: it regressed about 0.2-0.3 ms because it adds row copies without
  reducing the per-pixel blend math. A constant-color/fast-path HUD variant also
  had no measurable gain. Skipping `draw_hud` entirely saved about 2 ms, so HUD
  time is blend arithmetic, not framebuffer scatter. A row-buffered
  `draw_surface` was also reverted earlier (about 1 ms regression).
- Visual state is padded to 8192 words (`ST_WORDS`); app fields follow at
  `APP_BASE = 8192` with `APP_WORDS = VIS_WORDS = 8256`. Hot state accesses
  use `& 8191` plus `requires st.len() >= ST_WORDS`, letting the bounds prover
  remove checks in simulation and render helpers.
- `blend_px565` works directly on the byte-swapped RGB565 representation.
- SAR ADC `adc_power_on` sets `SENS_SAR_PERI_CLK_GATE_CONF.saradc_clk_en`
  (bit 30, offset 0x104); this removes the 90 ms battery timeout hitch.
- `app_init` starts at volume 0 and writes that zero to the ES8311 DAC volume
  register (`0x32`) at startup, because `audio_codec_init` sets the codec to
  45%. The device boots silent; the user or test harness raises volume with
  BOOT button taps.
- Platform/BSP/ESP32-S3 dependency pins were synced to the reviewed ADC fix and
  runtime Memory capability.

## RTOS versus bare metal

Recommendation: keep PureBloodedRTOS. The measured frame is now dominated by
CPU rendering (~17 ms) with display DMA overlapped (0.2-0.3 ms wait). The
remaining scheduling/touch/UI/loop overhead is about 2-3 ms of the ~22 ms frame.
Removing the RTOS would at best recover part of that while requiring a new
bare-metal design for the core-1 audio task, its GDMA I2S interrupt, and the
display submit path. The audio synth already runs on core 1 at ~46% of its 8 ms
slot. Revisit only if a later change makes scheduler overhead measurable and
dominant.

`render_water` math remains the largest render cost (roughly 6 ms after the
column-walk change); HUD is about 2 ms and dominated by alpha-blend arithmetic.
Row buffering did not help either path.

## FFI / interface audit

- No firmware, BSP, platform, OS, or app code uses FFI, C, assembly, or
  generated non-Blood code. `blood-esp32-demo/blood/package.blood` has no
  `ffi: Ffi {}` entry.
- Fixed platform memory is exposed only through `runtime.Memory.open`, which
  validates each range and alignment against the root-owned
  `std.mem.MemoryMap` and returns a non-forgeable `std.mem.OwnedMemory` handle.
  The four handles (framebuffer, visual state, audio state, background cache)
  are pinned in `MemSlices`; slices borrow them for the duration of use.
- PureBloodedPlatform, PureBloodedESP32S3, and PureBloodedBSP implement
  drivers, MMIO register access, PSRAM, I2S, display, touch, and audio in
  Blood; no FFI/extern declarations were found in those crates.
