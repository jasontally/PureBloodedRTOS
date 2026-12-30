# Architecture review 1 — esp32s3 live integration

Reviewer: `opencode-go/claude-haiku-5-5#low` (two passes: initial review, then
re-review after fixes). Scope: all `.blood` files, `docs/interface.md`,
`package.blood`, `linker/internal_ram.ld` in `PureBloodedESP32S3`.

## Verdict

Final: **approved for host-level merge; no blocker or high findings remain.**
On-device flashing is gated on the reviewer's register-layout cross-check (R1),
done against ESP-IDF ESP32-S3 register headers before device tests.

Host gate (target-branch compiler + `/tmp/stdstore-pureblooded`): check ok,
12/12 host tests pass, lint 0 findings.

## Resolved findings

Initial pass reported 5 high, 5 medium, 7 low findings. Resolutions:

- High 1 (bootloader entry ignored outcomes): `boot.boot` calls
  `BootTarget.enter`/`recover`; `startup.blood` match simplified, doc updated.
- High 2 (`systimer_ticks_to_ns` overflow): verified `runtime.ticks_to_ns`
  divides first (`rem < 16e6`, `rem * 1e9 < 1.6e16 < u64::MAX`); no overflow.
- High 3 (THREADPTR clobber): `probes.probe_cpu` saves/restores previous value.
- High 4 (flash cache constraint): documented internal-RAM/cache precondition
  in `startup.blood` and `docs/interface.md`.
- High 5 (app/bootloader overlap): documented board bootloader linker layout
  disjointness requirement; `internal_ram.ld` marked probe-only.
- Medium 6 (stale force-download flag): `startup.clear_recovery_flag` clears it
  before normal boot.
- Medium 7 (time monotonic/sleep): `systimer_now_ticks` falls back to direct
  reads instead of 0; `systimer_sleep_us` has a 10M stalled-poll bound.
- Medium 8 (interrupt wiring): `irq_register` rollback kept; `irq_route`
  rejects reserved CPU IRQs 0/8/9; checked `soc.intr_route` returns unit.
- Medium 9 (doc/test mismatch): test coverage sentence corrected.
- Low 11/13/15/16: Flash doc comment, `decimal_digits` zero branch,
  `boot.PARTITION_TABLE_OFFSET` reference, `internal_ram.ld` LMA=VMA note fixed.
- Low L1/L2: stall-bound behavior and std-store path documented.

## Verified register references (R1)

Cross-checked against ESP-IDF `soc/esp32s3/register/soc/*` and HAL LL headers:
USB-Serial-JTAG EP1/CONF0/RTC USB PHY bits, UART CLK_CONF/CONF0/CLKDIV/status
fields, SPI_MEM CMD/ADDR/CTRL/CLOCK/USER/USER1/USER2/MISO_DLEN/MISC/W0 and
SPI0 core clock select, RTC_CNTL OPTION1 (+0x12C bit0) and USB_CONF (+0x120
bits 19/20), SYSTIMER CONF/UNIT0_OP/UNIT0_VALUE_HI(+0x40)/LO(+0x44) fields.
