# tca9554 interface

Status: done (package `tca9554`, namespace `tca9554`). Pure Blood, `caps: []`,
depends only on `drivers.I2c` and `runtime.Time` service interfaces. No chip
registers are programmed in this package.

## API

- Constants: `DEFAULT_ADDR = 0x20`, `REG_INPUT = 0x00`, `REG_OUTPUT = 0x01`,
  `REG_POLARITY = 0x02`, `REG_CONFIG = 0x03`, `PIN_COUNT = 8`.
- `Config { port: u8 = 0, addr: u8 = DEFAULT_ADDR }`,
  `Error { I2c, InvalidPin { pin } }`.
- `read_reg(cfg, reg) -> u8 needs { drivers.I2c } fails { Error }`
- `write_reg(cfg, reg, value) needs { drivers.I2c } fails { Error }`
- `set_direction(cfg, input_mask: u8)` — 1 bit = input, 0 = output.
- `configure_outputs(cfg)` — direction register = `0x00` (all outputs).
- `set_output(cfg, pin: 1..8, high)` — read-modify-write of `REG_OUTPUT`,
  preserving other pins.
- `read_input(cfg, pin: 1..8) -> bool`.
- `reset_output(cfg, pin, low_ms, high_ms) needs { drivers.I2c, runtime.Time }`
  — drive low, delay, drive high, delay.

Invalid pin numbers fail `Error.InvalidPin`; I2C failures map to `Error.I2c`.
Host tests provide a fake `drivers.I2c` and `runtime.Time` layer (see board
package tests).
