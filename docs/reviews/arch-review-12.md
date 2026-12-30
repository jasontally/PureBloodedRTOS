# Architecture review 12: C6 interrupt-driven SYSTIMER/PLIC tick (RTOS stage 2)

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`):
APPROVE WITH NOTES for `port/common.blood` lines 35-50, 95-110, 475-495,
530-565, 665-690 and `port/esp32c6.blood` lines 1-10 (plus std/port and
compiler glue/test chunks). No blocker/high/medium findings. Low notes:
port/esp32c6 comment said CPU line 1 (fixed to line 2); tick_timer_stop leaves
SYSTIMER clock/counter running for Time.C6 (documented); start asserts hz>0
while tick_timer_start rejects out-of-range periods (assert trap). Delta
review of the follow-up comment changes: APPROVE, no findings.

Changes:
- `port/common.blood`: removed cooperative tick fields (`coop_period`,
  `coop_next`), `coop_tick_poll`, and idle/timer poll calls. `start()` now
  always calls `std.port.tick_timer_start(core, hz, tick_isr)` (S3 Xtensa and
  C6 RISC-V) and only registers cross-core handler on dual-core S3. Tick ISR
  runs from the SYSTIMER/PLIC interrupt; deferred switch happens at ISR exit.
- `port/esp32c6.blood`: keeps only `port_dual_core()` target fact; comments
  document SYSTIMER target0/PLIC CPU line 2 interrupt tick.
- `docs/architecture.md`, `docs/port.md`: C6 direct-switch port and
  SYSTIMER/PLIC interrupt tick verified on hardware.

Evidence (`blood-dev-new9`, stdstore-new9):
- PureBloodedRTOS tests 91/91 passed; `check` ok; `lint` 0 findings.
- C6 hardware probe (two equal-priority spinning tasks, delayed higher-priority
  task): TASK_A, TASK_B, TASK_W each printed once; panic=0.
