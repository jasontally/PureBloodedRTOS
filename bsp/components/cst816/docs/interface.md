# cst816 interface

Status: done (package `cst816`, namespace `cst816`). Pure Blood, `caps: []`,
depends on `drivers.I2c` and `bsp` types. Single-point capacitive touch.

## API

- Constants: `DEFAULT_ADDR = 0x15`, `REG_REPORT = 0x01`, `REG_CHIP_ID = 0xA7`,
  `REG_DISABLE_AUTO_SLEEP = 0xFE`, `INVALID_COORD = 0x0FFF`.
- `Config { port, addr = DEFAULT_ADDR }`, `Error { I2c }`.
- `Report { gesture, points, event, x, y }` — decoded 6-byte report from
  register `0x01`: `points = d[1] & 0x0F`, `event = (d[2] >> 6) & 3`,
  12-bit `x`/`y` from `d[2..6]`.
- `chip_id(cfg) -> u8` — reads register `0xA7`.
- `init(cfg)` — probes the chip ID and disables auto-sleep (`0xFE = 1`). The
  board owns the reset line (for example via `tca9554.reset_output`).
- `read_report(cfg) -> Report`.
- `report_sample(report) -> bsp.TouchSample` — pure mapping: pressed when
  points > 0, event is not 1 or 3, and coordinates are not `0x0FFF`;
  `lift_only` marks event 1 with zero points (collapsed tap).
- `read_sample(cfg) -> bsp.TouchSample`.

CST816 protocol details live in `components/cst816/lib.blood`; the package
never touches SoC registers. Host tests provide a fake `drivers.I2c` layer.
