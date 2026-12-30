# Architecture review 12 — disable super watchdog after physical reset

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh review subagent, follow-up to read full files and register header).

## Verdict: APPROVE WITH NOTES (no blocker/high/medium findings)

Hardware reset cause after physical RESET was `SYS_SUPER_WDT` (`RTC_CNTL_RESET_STATE_REG`
raw `0xF492`), resetting every ~3.3 s; USB/esptool resets masked it. The fix
disables the super watchdog (SWD) in both `disable_watchdogs` and
`disable_watchdogs_direct`: unlock `RTC_CNTL_SWD_WPROTECT_REG` with
`0x8F1D312A`, set `SWD_DISABLE` (bit 30) and `SWD_BYPASS_RST` (bit 17) in
`RTC_CNTL_SWD_CONF_REG`, relock. Offsets and bit positions verified against
ESP-IDF `soc/esp32s3/register/soc/rtc_cntl_reg.h` 2115-2175.

Files/ranges read:
- `startup.blood`: 1-161 (whole file)
- `live_tests.blood`: 370-410
- ESP-IDF `rtc_cntl_reg.h`: 2115-2175

## Low findings (documented)

- Low (`startup.blood`:31-33): the doc comment's "USB resets can leave it
  masked" repeats the existing note at 21-22; observed on hardware (USB reset
  stable, physical RESET loops with SYS_SUPER_WDT) but no external citation.
- Accepted gap: `raw_disable_swd` has no unit test because it uses real MMIO
  addresses; `disable_watchdogs()` covers the SWD register writes with Mock.

## Validation

- `blood test live_tests.blood -k disable_watchdogs` -> 1 passed
- `blood test` -> 26 passed, 0 failed
- `blood check .` -> ok; `blood lint .` -> 0 findings
