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

1. **Target compiler emission**: with the fresh target compiler/std store,
   port `blood check` and `blood lint` pass with `port/` loaded. A target
   `esp32s3` build still fails in target compiler emission: `@section`
   functions emit `noinline section ".iram1.text" align 64 #0 {` which
   esp-clang/LLVM rejects (`expected '{' in function body`); with `@section`
   temporarily stripped, emission fails on `use of undefined value '%r_2'`
   (`ret i8 %r_2`). Both are reported to the target owner.
2. **Target runtime dispatch**: target implementation status lists ISR
   entry/dispatch, tick, and cross-core IPI as still landing. The port's
   handlers are written and IRAM-sectioned against the contract, but cannot
   be verified on target/hardware until dispatch lands.
3. **Release/merge of `std.port`/`std.target`**: the installed 0.0.23 compiler
   and sealed std store do not expose `std.port`/`@section`. `package.blood`
   keeps `unloaded: ["port/"]` so the host finish gate stays green; remove it
   when the target branch lands in the released compiler/std. The port's
   `.to_u64()` on a `u64` was fixed when the target compiler checked it.
4. **SMP verification**: the port implements per-core startup
   (`start`/`start_secondary`), a cross-core spinlock, cross-core yield kicks,
   and core-1 tick observation. Dual-core behavior needs target runtime and
   hardware/emulator tests once target dispatch is live.
5. **Hardware testing**: none yet; requires a coordinator hardware lease and
   backup per `resources/hardware.md`.

## Design constraints kept

- Kernel core remains target-independent and deterministic; host tests cover
  scheduling, blocking attempts/continuations, queues, event groups, stream
  buffers, notifications, timers, and SMP scheduling rules.
- The port never holds a root borrow across a context switch; kernel state is
  guarded by local interrupt masking plus one cross-core spinlock.
- All port APIs are Blood-native; no C runtime, newlib, heap-caps, globals,
  or FFI are used.
