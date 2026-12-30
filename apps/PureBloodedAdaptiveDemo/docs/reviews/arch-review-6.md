# Architecture review 6: C6 adaptive demo runs on PureBloodedRTOS

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes were signature
checks the reviewer could not see from scoped files:
- `purebloodedrtos.spawn(name, stack_depth, priority, param, core_id, entry)`
  matches port/common.blood; riscv32imac build and hardware run confirm.
- `runtime.now_ns()` requires `runtime.Time`, provided by `esp32c6.Time.C6`
  in demo_task's provide block; build and hardware run confirm.

Changes:
- `main.blood`: `main` initializes PureBloodedRTOS (Config number_of_cores=1,
  enable_timers=false), spawns "demo" (4096-word stack, priority 2, core 0,
  entry demo_task), starts 1000 Hz scheduler; `demo_task` owns the provide
  block and the full shared-core render/touch/GDMA display loop, ending each
  frame with `purebloodedrtos.delay(1)` so the idle task runs cooperative ticks.
- `package.blood`: adds purebloodedrtos Git dep rev
  ee6875e80af241187608228831946afd3cfa5f25 with caps [.Stdio]; app caps
  [.Stdio]; package.lock refreshed (11 verified deps).

Evidence:
- Host gates: test 2/2 passed; check ok; lint 0 findings.
- riscv32imac build ok: text 234066, data 16, bss 9104.
- Flashed at 0x100000; serial identical hashes/timing to bare-metal GDMA
  demo: detail=2, frame=0 ms=108 hash=42929, frame=10 ms=95 hash=25240,
  frame=40 ms=103 hash=58928, frame=100 ms=109 hash=6736.
- 60 s gate: port stayed present, 0 panic/WDT/backtrace matches, 1631 bytes
  serial, reached frame=730 ms=114.
