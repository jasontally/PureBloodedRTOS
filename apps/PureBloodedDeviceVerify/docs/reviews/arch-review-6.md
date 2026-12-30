# Architecture review 6: verification image runs on PureBloodedRTOS

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Notes were signature/unit
checks outside scoped files; confirmed by build and hardware:
- spawn(name, stack_depth_words, priority, param, core_id, entry) returns 0 on
  failure (port/common.blood).
- start(1000) is tick Hz; delay(1) is ticks and yields to idle cooperative
  tick polling.
- provide block includes Motion; verify_task never returns by design.

Changes:
- `main.blood`: public main initializes PureBloodedRTOS (number_of_cores=1,
  enable_timers=false), spawns "verify" (4096-word stack, priority 2, core 0,
  entry verify_task), starts 1000 Hz scheduler. verify_task owns the C6
  provide block and the full verification loop (boot self-tests, touch shim,
  silent boot, touch/dispatch/draw loop); end-of-loop now uses
  purebloodedrtos.delay(1) so idle runs cooperative C6 tick polling.
- `package.blood`: BSP pin cd0e7d39, C6 pin 7a79f208, purebloodedrtos dep rev
  ee6875e8 with caps [.Stdio]; app caps [.Stdio]; lock refreshed (10 deps).

Evidence:
- Host gates: test 8/8 passed; check ok; lint 0 findings.
- riscv32imac build ok: text 218940, data 16, bss 9104.
- Flashed at 0x100000; serial boot self-test:
  screen=368x448; mic runs=1 peak=158 nonzero=1016 ok=1;
  touch_sim runs=1 hits=2 ok=1; sim_mic ok=1; sim_touch ok=1; silent=1.
- 60 s gate: port stayed present, 0 panic/WDT/backtrace matches.
