# bsp interface

Status: done (package `bsp`, namespace `bsp`). Pure Blood, `caps: []`; depends
only on Platform `drivers` for the `SpiDmaTransfer` state type, no chip
registers, no app/game code, and no ESP-IDF/FreeRTOS coupling. Board packages implement these services and host tests provide fake
driver layers.

## Services

- `Display`:
  - `init() fails { BoardError }` — configure and initialize the panel.
  - `width() -> u32` / `height() -> u32` — native panel geometry.
  - `draw_rows(y0: u32, y1: u32, pixels: [u8]) fails { BoardError }` — stream
    RGB565 rows `y0..y1`.
  - `draw_rows_dma(y0: u32, y1: u32, data_addr: u64, bytes: u64, desc_addr: u64) fails { BoardError }`
    — stream rows from a DMA-capable RGB565 buffer at `data_addr` (`bytes`
    must equal `(y1 - y0) * width * 2`), using the 96-byte DMA descriptor
    region at `desc_addr`.
  - `draw_rows_dma_start(y0, y1, data_addr, bytes, desc_addr) -> drivers.SpiDmaTransfer fails { BoardError }`
    — send the window/command phase and start a continuous half-frame DMA
    without waiting; returns the platform SPI DMA state for the caller's
    interrupt handler and drive `drivers.spi_dma_irq_step`.
  - `wait_idle() fails { BoardError }` — wait for the last synchronous transfer
    (`Timeout` when the component transport reports not idle).
- `Touch`:
  - `init() fails { BoardError }` — reset/initialize the touch controller and
    interrupt input.
  - `poll(mut tracker: TouchTracker) -> Option<TouchEvent> fails { BoardError }`
    — return the next queued/hardware event. Pass the same tracker with `mut`
    on each call; the mutable borrow updates its state in the caller. Idle
    polls without an interrupt and without an active touch do not touch I2C.
  - `read_sample() -> Option<TouchSample> fails { BoardError }` — raw sample for
    diagnostics or debug overrides.
- `Audio`:
  - `init() fails { BoardError }` — configure amplifier, codec, and I2S TX.
  - `set_amplifier(on: bool) fails { BoardError }` — gate the speaker PA.
- `Backlight`:
  - `init() fails { BoardError }` — configure PWM timer/channel/pin.
  - `set_percent(percent: u32) fails { BoardError }` — set brightness using the
    BSP policy.
- `Board`:
  - `init() fails { BoardError }` — bring up display, touch, audio, backlight,
    and set the default backlight level.

## Types and helpers

- `Point { x, y }`, `TouchPhase` (`Down`, `Move`, `Up`),
  `TouchEvent { phase, point }`.
- `TouchSample { pressed, lift_only, x, y }`,
  `TouchTracker { max_x, max_y, was_down, last_x, last_y, skip_collapse,
  pending, pending_after }`.
- `TouchTracker.new(max_x, max_y)`, `TouchTracker.feed(mut t, sample, woke)`,
  `TouchTracker.next(mut t) -> Option<TouchEvent>`, `TouchTracker.clear(mut t)`,
  `TouchTracker.skip_next_collapse(mut t)`. The tracker mirrors the reference
  touch state machine: down/move/up edges, coordinate clamping, and synthesized
  down+up for woken lift-only (`event == 1`) taps.
- `clamp_coord(value, max) -> i32`.
- `backlight_duty(percent) -> u32` with 13-bit LEDC: 0 stays 0, percentages
  clamp to 100, and non-zero results below 64 floor to 64. Helpers:
  `BACKLIGHT_DUTY_BITS` (13), `BACKLIGHT_DUTY_MAX` (8191),
  `BACKLIGHT_DUTY_MIN` (64), `BACKLIGHT_DEFAULT_PERCENT` (80).
- `BoardError` categories: `NotReady`, `I2c`, `Gpio`, `GpioPin { pin }`, `Spi`,
  `Lcd`, `Ledc`, `I2s`, `Device`, `InvalidConfig`, `Unsupported`, `Timeout`.

## Tests

`bsp/bsp_tests.blood` covers backlight policy, coordinate clamping, and the
touch tracker state machine (no hardware or driver fakes needed).
