# Pure-Blood ESP32-S3 port gaps

The kernel core is pure Blood and target-independent. The ESP32-S3 port in
`port/esp32s3.blood` implements the port contract against the target interface
in `/Users/jtally/blood/blood-target/docs/pureblooded-target.md` on branch
`pureblooded-target`, with no C, assembly, FFI, or hand-written shims.

## Landed by the target piece

- `@section(".iram1.text")` function placement (noinline sectioned functions).
- `std.target` low-level primitives: `irq_save`/`irq_restore`, `core_id`,
  special-register read/write (`Ps`, `Cpenable`, `Ccount`, `Ccompare0/1/2`,
  `Interrupt`, `Intenable`, `Threadptr`, `Intclear`), compiler-owned
  `context_prepare`/`context_switch`, and `halt`.
- `std.port`: critical sections, `core_id`, `in_isr`, `fence`,
  `cycle_count`, `ContextId` lifecycle (`context_create`, `context_switch`,
  `context_destroy`, `context_current`,
  `context_request_switch_from_isr`), multi-slot heap-backed pinned roots
  (`RootId`, `set_root`, `find_root`, `with_root` — arbitrary `?Discard`
  values including captureless `fn` fields, up to 32 independent slots),
  IRQ registration/enable/disable/clear, `tick_timer_start`/`stop`,
  `send_crosscore_yield`, and `register_crosscore_handler`.
- `port/esp32s3.blood` type-checks with the branch compiler
  (`/tmp/blood-dev`) and sealed std store (`/tmp/stdstore-pureblooded`),
  including the cross-core spinlock (`std.sync.Atomic<u32>` in the root),
  task start/delete/reap, tick/cross-core ISRs, and blocking wrappers for
  queues, event groups, stream/message buffers, notifications, and timers.

## Remaining gaps / verification

1. **Target check/lint/build**: with target 0d5f9685
   (`/tmp/blood-dev` 00:43, `/tmp/stdstore-pureblooded` 00:46), port
   `blood check`, `blood lint`, `blood build --target esp32s3` ELF, and
   `--emit staticlib` all pass (`portprobe.elf` 88,848 bytes,
   `libportprobe.a` 1,208,284 bytes). Fixes landed in target: root-slice
   lowering, @section IR attribute ordering, unit/noreturn halt results, and
   pure-Blood 64-bit divide/mod runtime helpers.
2. **Target runtime dispatch/hardware**: target vector/runtime dispatch
   landed (Xtensa IRAM vectors, ISR save/restore, tick CCOMPARE auto-rearm,
   cross-core IRQ0, deferred switch, syscall context switch); split I/D linker
   fixed the data alias. On-device `rtos_probe2` after the fix printed
   `RTOS PROBE START`, `INIT PASS`, `IRQ_REGISTER TRUE`, `SPAWN PASS`,
   `TASK_A`, `TASK_B`, `CONTEXT_SWITCH PASS`, and repeated `RTOS PROBE PASS`
   with no reset loop; console probe printed continuously. Bootloader and
   WorldFlip were restored and verified booting. Verified: root init, spawn
   two task contexts + idle, bootstrap switch, task A yield -> task B via
   target syscall context switch, task-context USB output.
   Core0 `rtos_probe4` then passed: `DELAY PASS` (tick deferred-switch wake),
   `QUEUE_TIMEOUT PASS`, `NOTIFY_WAKE PASS` (stored notification value),
   `SELF_IPI_SEND PASS`/`SELF_IPI_RECV PASS` (FROM_CPU79 -> IRQ0 handler),
   repeated `RTOS PROBE4 PASS` with no reset loop. `rtos_probe5` then passed
   truly blocked notify wake (`NOTIFY_BLOCKED PASS`) and timer daemon
   one-shot callback outside the spinlock (`TIMER_CALLBACK PASS`; callback
   receives the timer handle, not the user timer id), repeated
   `RTOS PROBE5 PASS`. Remaining on-device verification: dual-core SMP tick
   IRQ15/cross-core IPI after target adds `std.port.start_core1(entry)`, then
   mark piece done. IRQ map updated to runtime `a6a2410`: tick core0=6,
   core1=15, crosscore=0.
   Earlier pre-fix attempts failed with no output/TG0WDT because IRAM
   `0x40370000..0x40378000` has no data alias; D/IRAM data/stack must use
   `0x3FC88000..0x3FCF0000` (`0x403...` data traps `EXCCAUSE=3`); fixed in
   esp32s3 `900fa30` (`.iram1.vectors`/`.text` IRAM, `.rodata`/`.data`/`.bss`/
   stack DRAM, stack top `0x3FCDB700`).
3. **Release/merge of `std.port`/`std.target`**: `package.blood` now loads
   `port/` unconditionally so app packages (WorldFlip) can consume the RTOS
   and port with the target-branch compiler/store; the installed release
   0.0.23 compiler lacks `std.port`/`@section` until the target branch merges.
   Target-branch `check`, `lint`, and `test` (78 passed) pass with `port/`
   loaded; `spawn`/`start`/blocking port APIs are in namespace
   `purebloodedrtos`. The port's `.to_u64()` on a `u64` was fixed when the
   target compiler checked it.
4. **SMP verification**: the port implements per-core startup
   (`start`/`start_secondary`), a cross-core spinlock, cross-core yield kicks,
   and core-1 tick observation. Core0 tick/delay/queue timeout/blocked
   notify/timer callback/self-IPI are hardware-verified; core1/APPCPU bring-up
   waits on target `std.port.start_core1(entry)` for a joint SMP slot.
5. **Hardware testing**: core0 probes passed under coordinator leases with
   bootloader + WorldFlip restored after each run. Stack depths are FreeRTOS
   words and the port converts `stack_depth * 4` bytes (min 1024) for
   `std.port.context_create`.

## Design constraints kept

- Kernel core remains target-independent and deterministic; host tests cover
  scheduling, blocking attempts/continuations, queues, event groups, stream
  buffers, notifications, timers, and SMP scheduling rules.
- The port never holds a root borrow across a context switch; kernel state is
  guarded by local interrupt masking plus one cross-core spinlock.
- All port APIs are Blood-native; no C runtime, newlib, heap-caps, globals,
  or FFI are used.
