# drivers architecture review 6

Reviewer: `opencode-go/claude-haiku-5-5#low` (independent review subagent).
Scope:
- `drivers/spi.blood` lines 1-260, 300-430, 520-619
- `drivers/drivers_tests.blood` lines 350-420
- `drivers/docs/interface.md` lines 60-115

## Verdict: APPROVE

No blocker, high, medium, or low findings.

## Findings resolved before review

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| Medium | `drivers/spi.blood` | `SPI_SLAVE_REG` used `CLK_MODE=3` (SCLK always on), leaving the ST77916 QSPI panel blank; hardware tests show `CLK_MODE=0` (SCLK stops while CS inactive) displays correctly, matching ESP-IDF `spi_ll_master_init` (`slave.val=0`). | Replaced `SLAVE_CLK_ALWAYS_ON` with `SLAVE_CLK_MODE_IDLE_OFF` (0) at all writes; added `drivers_tests.blood` assertion on low bits of `SPI2_BASE + 0xE0`. |
| High | `drivers/spi.blood` | Quad color writes need IO1 (MISO/FSPIQ) routed as a matrix output with input enabled; it was input-only. | Routes IO1 through `spi_route_out(pin, sig.q, true)` when `data2` or `data3` is set; keeps `spi_route_in` for single-line configs. Added test assertion for matrix select 102. |

OEN_SEL changes for SPI and LEDC were tried during hardware debugging and tested on the panel; keeping `OEN_SEL=1` (GPIO_ENABLE output enable) works, so no OEN change is in this diff.

## Hardware verification

Waveshare ESP32-S3-Touch-LCD-1.85C, pure-Blood XIP build: ST77916 title screen renders correctly (`WORLD FLIP`, `TAP TO START`, hints), with assets mapped from flash `0x200000` through the DROM data cache. BSP `st77916` fix, SPI `CLK_MODE=0`, and asset flash at `0x200000` were all required on hardware.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedPlatform`:

- `~/.blood/bin/blood test drivers/drivers_tests.blood` -> `ok listed=0 picked=13 executed=13 passed=13 failed=0 skipped=0 refused=0`
- `~/.blood/bin/blood check drivers/` -> `ok: check`
