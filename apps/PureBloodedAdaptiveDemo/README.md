[![PureBloodedAdaptiveDemo — One layout core for multiple panels](assets/og.svg)](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/PureBloodedAdaptiveDemo)

# PureBloodedAdaptiveDemo

ESP32-C6 board/wiring entry for the shared Ichor Skimmer / Crimson Synth core
(`apps/blood-esp32-demo/core`, package `blooddemocore`). The same core runs on
the round ESP32-S3 board; this entry supplies the C6 board package, the
low-power capability profile, and the C6 display/clock wiring.

The C6 is the low-detail device profile: single core, 160 MHz, no FPU, SIMD, or
PSRAM. What that changes:

- **1:1 canvas:** `fit_native_for` centers the 360×360 core unscaled in the
  368×448 panel (4 px black side margins, 44 px top/bottom). Rows are copied
  directly with `fill_display_words_native` instead of per-pixel scaling.
- **Reduced detail:** half-horizontal-resolution sky rows and quarter-vertical-
  resolution water strips; optional particle pools are halved (`quality.blood`).
- **Static-row skip:** the core title band and the black margins are sent to the
  panel only on the first frame or on an ambient/game mode change; per-frame DMA
  covers only the changing content rows.
- **DMA without per-word register writes:** the 16-row batch buffer lives at
  `C6_DISPLAY_DMA_BASE + 0x100` and is written through a capability-checked
  `std.mem.OwnedMemory` slice; `bsp.Display.draw_rows_dma` sends each batch.
- **Real-time game pacing:** the shared game simulation advances by elapsed
  time (`P_DT_Q8`), not frame count, so Ichor Skimmer speed, jumps, obstacle
  spacing, crash pause and the idle timeout match the S3. The ambient
  `HIDDEN GAME: HOLD TO PLAY` pill is drawn by the shared core.

Measured on the C6 V2 board: ambient frame time dropped from ~113–117 ms
(~8.5 fps) to ~70–78 ms (~13–15 fps) after these adaptations; in-game frames
are ~75–95 ms. Touch injection for recording/tests uses the UART command
`T <x> <y> <down>` in 368×448 panel coordinates (echoes `SIM x y d`; latched
until reset).

## Stack layers

See [Stack layers](../../README.md#stack-layers) in the root README for the diagram, layer map, and dependency table.
