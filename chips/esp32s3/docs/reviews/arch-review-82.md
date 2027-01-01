# Architecture review 82 — ESP32-S3 RTC watchdog arm and ANA_CONFIG read-mask write

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/startup.blood 1-181; chips/esp32s3/live_tests.blood 395-430; chips/esp32s3/phy_i2c.blood 1-115, 440-660, 820-845.

## Verdict: APPROVE WITH NOTES

- Verified RTC WDT arm clears EN/procpu/appcpu/stages, sets stage0=3 system reset and flashboot_mod_en=1, writes WDTCONFIG1=ticks>>1, locks WPROTECT; hardware test reset the S3 without power cycle.
- Verified read path writes ~read-mask(block) to ANA_CONFIG 0x6000E044 before read command and write path does not touch ANA_CONFIG; tests cover block 0x66/0x62.
- LOW notes addressed before commit: clear mask now derives from RTC_CNTL_WDT_DISABLE_MASK plus bits10/11; write-path test now preserves a nonzero E044 sentinel.
- No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+changes: check ok, 555 passed, 0 lint findings.
