# Architecture review 11: C6 cooperative SYSTIMER tick (RTOS stage 1)

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: coop_tick_poll
starvation ceiling should be stated in its comment (added); repeated
port_dual_core() poll check is negligible (left).

Changes:
- New `port/esp32c6.blood`: C6 SYSTIMER MMIO init/ticks (0x6000A000, 16 MHz)
  via std.hw; `port_dual_core()` true on Xtensa PortMode 0, false on direct
  RISC-V.
- `port/common.blood`: RtosState coop_period/coop_next; start() uses
  cooperative SYSTIMER tick on C6 (period = 16MHz/hz, next = now + period);
  S3 keeps std.port tick timer + crosscore registration. `coop_tick_poll()`
  runs at the top of idle/timer task loops, advances the period and invokes
  tick_isr(); tick_isr direct-switches because in_isr() is false on C6.
  Replaced PORT_DUAL_CORE guards with port_dual_core().
- Ceiling: tick delivery is cooperative, not SYSTIMER/PLIC interrupt yet; a
  non-yielding task starves ticks. Single-core C6 configs use
  number_of_cores = 1.

Evidence:
- Host gates: test 91/91 passed; check ok; lint 0.
- C6 hardware probe c6rtosprobe (temp workspace with RTOS + esp32c6; Config
  number_of_cores=1, enable_timers=false; spawn t1 prio2, t2 prio1; start
  1000 Hz): serial 5582 bytes/10 s:
  boot/inited/spawned 1 2 -> task1 start -> task1 delay -> task2 start ->
  task2 delay -> task1 resumed -> task2 resumed -> task1 done -> task2 done ->
  alternating task1/task2 tick every delay(20), no panic.
- Compiler fix in jasontally/blood riscv-port commit: Ccount reads CSR 0x7e2
  (rdcycle traps illegal on C6).
- Device restored to known-good C6 demo afterward.
