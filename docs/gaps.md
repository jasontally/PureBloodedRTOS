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
2. **Target runtime dispatch/hardware**: target tick/irq_register/
   cross-core dispatch is currently fail-closed pending vector dispatch. The
   port's handlers are written and IRAM-sectioned against the contract, and
   builds link cleanly. Two board attempts (wrapped ELF at 0x0, ROM loaded
   segment(s) and entered 0x4037002c) produced no probe output and looped with
   TG0WDT_SYS_RST; even a 528-byte raw-byte probe with no strings/heap/RTOS
   and direct USB register writes emitted nothing. Bootloader and WorldFlip
   were restored and WorldFlip booted after both runs. Root cause found by
   target: IRAM `0x40370000..0x40378000` has no data alias; D/IRAM data/stack
   must use the `0x3FC88000..0x3FCF0000` alias (`0x403...` data traps
   `EXCCAUSE=3`). Fixed in esp32s3 commit `900fa30` (split I/D linker:
   `.iram1.vectors`/`.text` in IRAM, `.rodata`/`.data`/`.bss`/stack in DRAM,
   stack top `0x3FCDB700`). Rebuilt RTOS probe2 ELF has `.rodata` at
   `0x3FCA0D38`, `.data`/`.bss` in DRAM and `image_info`-valid segments; target
   compiler/store 01:25 pass port check/lint and ELF build. Hardware run still
   to be repeated under lease. IRQ map updated to runtime `a6a2410`: tick
   core0=6, core1=15, crosscore=0.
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
