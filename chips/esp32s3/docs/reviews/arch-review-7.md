# Architecture review 7 — disable ROM RTC watchdog flash-boot reset

Reviewer: `opencode-go/claude-haiku-5-5#low` (independent review subagent).
Scope:
- `startup.blood` lines 1-105
- `live_tests.blood` lines 355-385
- `docs/interface.md` lines 185-195

## Verdict: APPROVE WITH NOTES (no blocker/high/medium findings)

## Root cause

A cold power-on boot goes through the ROM bootloader, which leaves the ESP32-S3
RTC watchdog in flash-boot mode (`RTC_CNTL_WDT_FLASHBOOT_MOD_EN`, default 1).
The standalone firmware only disabled TIMERG0/1 MWDT flash-boot watchdogs, so a
cold boot reset the chip every ~2.4 s. Flashing via esptool uploads a stub that
disables the RTC watchdog and uses a USB chip reset, which masked the bug until
the next real power cycle.

## Fix verified

- `disable_watchdogs_direct` and `disable_watchdogs` now also call
  `raw_disable_rwdt` / `disable_rwdt`: unlock `RTC_CNTL_WDTWPROTECT` with
  `0x50D8_3AA1`, feed `RTC_CNTL_WDTFEED` bit31, clear EN bit31,
  FLASHBOOT_MOD_EN bit12, and all four stage fields bits 30:19, then relock.
- Register offsets match `esp32s3/rtc_cntl_reg.h`: WDTCONFIG0 0x98,
  WDTFEED 0xAC, WDTWPROTECT 0xB0.
- Direct and Mmio paths perform the same unlock/feed/clear/relock sequence.
- Mock test verifies the MWDT and RWDT disable masks and that unrelated bits
  (0x7E001) are preserved.

## Low notes

- Reviewer did not check register offsets against `rtc_cntl_reg.h`; verified by
  the implementing session.
- Feed write and direct raw path are not covered by the host mock test; direct
  path runs on hardware at boot before any service layers exist.
- `docs/interface.md` long line wrapped to match the paragraph.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedESP32S3` with target compiler and
`BLOOD_STD_STORE=/tmp/stdstore-pureblooded`:

- `test live_tests.blood` -> `ok listed=0 picked=19 executed=12 passed=19 failed=0 skipped=0 refused=0 cached=7`
- `check .` -> `ok: check`
- `lint .` -> `ok: 0 lint findings`
