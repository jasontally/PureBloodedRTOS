# es8311 interface

Status: done (package `es8311`, namespace `es8311`). Pure Blood, `caps: []`,
depends on `drivers.I2c` and `runtime.Time` service interfaces. ES8311 mono
audio codec register sequence for playback (16-bit samples in 32-bit slots,
MCLK 256x fs; the reference S3 board runs 32 kHz, the C6 board runs 48 kHz
for a 100 Hz..16 kHz sweep).

## API

- Constants: `DEFAULT_ADDR = 0x18`, `REG_CHIP_ID1 = 0xFD`, `REG_CHIP_ID2 = 0xFE`.
- `Config { port, addr = DEFAULT_ADDR }`, `Error { I2c }`.
- `read_id(cfg) -> (u8, u8)` — reads chip ID registers; an ES8311 returns
  `(0x83, 0x11)`.
- `init(cfg) needs { drivers.I2c, runtime.Time }` — runs the I2C register
  initialization sequence from the working board demo (20 ms delay after the
  first control write). All I2C failures propagate as `Error.I2c` (the legacy
  C-style firmware ignored several write errors; the component does not).
- `enable_microphone(cfg, digital_mic)` — enables the analog (or PDM digital)
  microphone path and sets ADC gain `0xC8`.
- `set_microphone_gain(cfg, gain)` — sets the PGA gain step (0..7, clamped).
- `set_volume(cfg, percent)` — sets DAC volume (0..=100 clamped; 0 = digital zero).
- `set_mute(cfg, mute)` — sets or clears DAC_REG31 mute bits 5 and 6.

The board owns amplifier control and I2S transport wiring. Host tests provide
fake `drivers.I2c` and `runtime.Time` layers.
