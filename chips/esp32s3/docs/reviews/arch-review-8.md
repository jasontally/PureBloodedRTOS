# Architecture review 8 — IRAM clock/PSRAM bring-up call path

Reviewer: `opencode-go/claude-haiku-5-5#low` (independent review subagents, three rounds).
Scope: `clock.blood` 40-185, `psram.blood` 165-219/335-384/515-674, `linker/app.ld` 1-100, `docs/interface.md` 75-100, plus `PureBloodedPlatform/soc/mmio.blood` and `soc/clock.blood` register/clock helpers.

## Verdict: APPROVE (no open findings)

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| High (pre-review audit) | `clock.blood` | CPU/BBPLL clock bring-up ran from flash XIP in the World Flip app layout; ESP-IDF bootloader runs it from IRAM. | Annotated `configure_cpu_clock_240` and all analog-I2C/BBPLL/voltage helpers `@section(".iram1.text")`. The small `soc.reg_*`/Field helpers stay in flash: forcing them into `.iram1.text` made PSRAM bring-up hang on hardware, while the clock-only annotations booted and reported `cpu240=1`. |
| Medium | `clock.blood` `pll_on` | Derived `Eq` for `Option<CpuClkSrc>` could emit a flash-resident comparison called from IRAM clock bring-up. | Replaced with pattern `match` on the enum tag; re-reviewed. |
| Medium | `psram.blood` cache helpers | `dcache_ctrl_64k`, `dcache_dataarray_64k`, `dcache_usage_64k` were not IRAM-marked, and reviewer initially could not verify the full PSRAM helper chain. | Tried marking the three helpers; together with the `soc.reg_*` annotations this hung PSRAM boot on hardware before the memory log. Reverted those annotations in ESP32S3 `fb9c425` and Platform `1cdef85`. The PSRAM helper annotations that hardware-verified before remain; clock-only annotations stay and boot cleanly. |
| Low | `linker/app.ld:6` | Header comment said 64 KiB stack while `__stack_size = 32K`. | Corrected comment to 32 KiB stack. |

Round 1 APPROVE WITH NOTES (verify soc callees), round 2 CHANGES REQUESTED (derived Eq, verify PSRAM helpers), round 3 APPROVE.

## Remaining gaps (not changed)

- Stack overflow guard / stack high-water instrumentation needs target `std.port` support.
- Generic PSRAM DMA requires 64-byte DCache line alignment or explicit cache sync; current World Flip framebuffer is internal SRAM (`memory.blood` `INTERNAL_FB_BASE`), so the display path does not depend on PSRAM DMA cache sync.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedESP32S3` and `/Users/jtally/blood/PureBloodedPlatform`:

- ESP32S3: `test .` -> 20 passed, `check .` ok, `lint .` 0 findings
- Platform `soc`: `test soc` -> 11 passed, `check soc` ok, `lint soc` 0 findings


## Hardware note (2026-12-27)

World Flip built with ESP32S3 `fb9c425`, Platform `1cdef85`, BSP `83a702b`, RTOS `4badd20` booted stably on the Waveshare board (no reset loop): title ~58.2 fps, play order 1 ~41.5 fps, `cpu240=1`. An intermediate build with all `soc.reg_*` helpers plus the three pure `dcache_*` helpers marked IRAM hung before the PSRAM memory log; those annotations were reverted.
