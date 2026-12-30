[![PureBloodedAdaptiveDemo — One layout core for multiple panels](assets/og.svg)](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/PureBloodedAdaptiveDemo)

# PureBloodedAdaptiveDemo

Device-agnostic PureBlooded demo layout/state/render core, first running on the
Waveshare ESP32-C6-Touch-AMOLED-1.8 (368x448 CO5300/CST820). The current row
buffer supports panel widths up to 448 px and even panel heights; other panels
fail after board init with a clear message instead of trapping. Audio is wired
through the board package and stays silent by default (DAC volume 0, amplifier
off).

- `layout.blood`: computes all geometry from the panel width/height
  (`layout_for(360, 360)` and `layout_for(368, 448)` both fit without overlap).
- `state.blood`: pure input state machine and deterministic synthetic touch
  event shim (`sim_event`) for testing without physical touch.
- `render.blood`: RGB565 row renderer for header/footer, touch buttons, animated
  water band, and touch ripple.
- `main.blood`: C6 live-layer wiring over the `waveshare_esp32c6_touch_amoled_1_8`
  board package; uses `bsp.Display.width()/height()` at runtime, polls
  `bsp.Touch`, runs the touch simulation shim once at boot, and draws in
  two-row batches (CO5300 needs a window of at least two rows) with
  `bsp.Display.draw_rows` (polled SPI2; board init configures I2S0/ES8311 at
  volume 0 with the amplifier off).

Hardware verified on ESP32-C6 V2:

```text
=== PUREBLOODED ADAPTIVE DEMO ===
screen=368x448 compact=0
play=(15,353,161,52)
reset=(191,353,161,52)
sim_down frame=4
sim_down frame=6
sim_done play_count=2
```

`blood-dev test`: 4/4 passed, `check` ok, `lint` 0.

## Stack layers

See [Stack layers](../../README.md#stack-layers) in the root README for the diagram, layer map, and dependency table.
