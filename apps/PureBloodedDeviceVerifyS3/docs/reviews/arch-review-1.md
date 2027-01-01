# Architecture review 1 — ESP32-S3 DeviceVerify baseline

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

## Round 1 — CHANGES REQUESTED

Files read: main.blood 1-347, package.blood, linker.ld, README.md, skill SKILL.md.

- HIGH main.blood:256-270 — `amp_ok` failure still printed `silent=1`. Fixed: log `amp_off failed` and return before `silent=1`.
- MEDIUM main.blood:216-219 — discarded bring-up/init/clock results. Fixed: `usb_serial_jtag_init` and `configure_cpu_clock_240` failures return 1; `bring_up_default_peripherals` returns u64 and stays a plain call.
- MEDIUM main.blood:193,329 — dropped draw failures. Fixed: log `draw failed` and keep dirty state for retry.
- LOW main.blood:337-347 — tile-center test only. Fixed/addressed: added tile-center test matching validated taps; hardware runs cover the rest.
- LOW README.md:21 — mic tap y=79 vs 78. Fixed: README uses `P 93 78`.
- LOW main.blood:214,218 — two watchdog calls. Fixed: comment documents direct disable before bring-up and full disable after bring-up.

## Round 2 — APPROVE WITH NOTES

Files read: main.blood 1-353, package.blood, linker.ld, README.md, skill SKILL.md.

- MEDIUM main.blood:272 — initial draw failure returned instead of retrying. Fixed: keep dirty initial state so the loop retries.
- LOW README.md — watchdog comment not repeated. No action; code comment owns it.
- LOW linker.ld:15-16 — layout consistent; no action.

No open blocker, high, or medium findings at ship time.

Gate after fixes: `check ok`; `test` 479 passed, 0 failed; `lint` 0 findings; esp32s3 build ok. Hardware gate: 60 s port-stable, one boot banner, 23 status replies over 15 s, no panic/WDT/backtrace/draw failure.
