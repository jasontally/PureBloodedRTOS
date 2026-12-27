# ESP32-S3 port (`port/esp32s3.blood`)

Status: implemented against the target interface contract in
`/Users/jtally/blood/blood-target/docs/pureblooded-target.md` (`std.target`,
`std.port`, `@section(".iram1.text")`). With target build 0d5f9685
(`/tmp/blood-dev` 00:43, `/tmp/stdstore-pureblooded` 00:46), `blood check`
and `blood lint` pass with `port/` loaded, and both `blood build --target
esp32s3` ELF and `--emit staticlib` of the port probe pass. Hardware/SMP
execution is still pending.

The port is pure Blood and uses no C, assembly, FFI, or hand-written shims.

## Target contract used

- `std.target`: `irq_save`/`irq_restore`, `core_id`, special registers,
  compiler-owned context prepare/switch, `halt`.
- `std.port`: `interrupt_save`/`restore`, `core_id`, `in_isr`, `fence`,
  `cycle_count`, `ContextId` lifecycle (`context_create`, `context_switch`,
  `context_destroy`, `context_current`,
  `context_request_switch_from_isr`), multi-slot pinned roots
  (`RootId`, `set_root`, `find_root`, `with_root`), IRQ registration,
  `tick_timer_start`/`stop`, `send_crosscore_yield`,
  `register_crosscore_handler`.
- `@section(".iram1.text")` for ISR entry handlers and context-sensitive
  paths.

## Design

### Root state and cross-core lock

- `init(Config)` builds `Kernel` + `TimerService`, pins one `RtosState` root
  with `std.port.set_root` (heap-backed multi-slot root, so no Storable bound
  or size ceiling), and returns. `RtosState` holds the kernel, timers,
  per-task `ContextId` table, per-task user entry table, startup flags, and a
  `std.sync.Atomic<u32>` spinlock.
- `with_rtos_setup` is the setup-only public root accessor: it masks local
  interrupts, takes the kernel spinlock, borrows the root found with
  `std.port.find_root<RtosState>()`, unlocks, and restores interrupts. It is
  non-reentrant: `f` must not call a port API or user callback and must not
  context switch. Setup/app code uses it to create kernel objects (queues,
  event groups, etc.) with the matching `*_attempt`/blocking port APIs.
- Cross-task/ISR mutations mask local interrupts with
  `std.port.interrupt_save`, take the spinlock, mutate the kernel through a
  short root borrow, and release the lock before any `context_switch` or ISR
  return. No root borrow is held across a switch.
- User callbacks never run under the spinlock: timer callbacks/pended calls,
  idle hook, tick hook, and TLS delete callbacks are resolved under the lock
  and invoked after unlock (the kernel keeps inline invocation as its default
  for deterministic kernel tests; `init` enables the deferred port mode).
- Deleted tasks that were running (`delete_task` self or other core) are
  marked zombies carrying their exact `ContextId`; their target contexts are
  destroyed by `after_switch` on the owning core after the context switch has
  actually left the old stack. Idle reaping destroys non-zombie contexts and
  skips zombie ones. A zombie's stack is retained until its core next switches
  (external delete kicks that core; self-delete switches immediately). A task
  deleted before first run leaves via `abandon_deleted_task`.
- Cross-core wakeups: after kernel operations, the port checks
  `Kernel.yield_pending_core(other)` and calls
  `std.port.send_crosscore_yield(other)` when needed.

### Stack budget (ESP32-S3)

Each task stack consumes `stack_depth` words × 4 bytes (`stack_bytes`), plus
context/TCB metadata, from the target's static Blood heap (the same heap used
by `RtosState` Vectors and application `Vec`/`String` allocations). Target
final runtime (branch `pureblooded-target` `4591fcde`, compiler/store 02:16)
reduced reserves for WorldFlip memory fit: heap 64 KiB → **32 KiB**, ISR
stacks 8 KiB total (4 KiB/core), core1 stack 8 KiB, emutls 4 KiB. Budget every
task set as `sum(depth_words) * 4 + metadata <= 32 KiB`; probe6 (core0+core1)
uses two 2048-word tasks plus two 384-word idle tasks = 19,456 stack bytes,
leaving ~12 KiB for metadata/objects. The 384-word idle stack is 1536 bytes,
matching ESP-IDF `CONFIG_FREERTOS_IDLE_TASK_STACKSIZE=1536`. Probe5c's 25,600
stack bytes is close to the 32 KiB ceiling and should be trimmed if more
tasks/objects are added. The
final default linker uses the full IRAM/DRAM layout and a 32 KiB main stack
with `__stack_top = 0x3FCF0000` (earlier esp32s3 `900fa30` linker used
`0x3FCDB700` with 64 KiB stack); the port does not hardcode the stack top.
The word→byte conversion is exercised by the target probes; `port/` is not
loaded by the host release compiler, so no host unit test covers it.

### Stack and data address aliases (ESP32-S3)

ESP32-S3 IRAM at `0x40370000..0x40378000` has no data alias; D/IRAM maps to
the data alias `0x3FC88000..0x3FCF0000`. Stack pointers and data/bss accesses
in the `0x403...` alias trap (`EXCCAUSE=3`). The port does not hardcode stack
addresses: `std.port.context_create` allocates each task stack in valid data
SRAM and returns a data-alias stack pointer (current final default stack top
`0x3FCF0000` with 32 KiB main stack; esp32s3 `900fa30` used `0x3FCDB700` with
64 KiB). The linker script and `BootTarget`/bootstrap stack top must use the
data alias; the earlier hardware probe traps/no-output were caused by linking
stack/data in the `0x403...` alias. This is fixed in esp32s3 commit `900fa30`
(`linker/internal_ram.ld` splits IRAM text at `0x40370000+` and DRAM
rodata/data/bss/stack at `0x3FC88000+`); rebuilt RTOS probe2 now has
`.iram1.vectors`/`.text` in IRAM,
`.rodata` at `0x3FCA0D38`, `.data`/`.bss` in DRAM, and target runtime
`/tmp/blood-dev` 01:25 + `/tmp/stdstore-pureblooded` 01:25 passes port
check/lint and builds ELF/staticlib.

### Tasks and startup

- `start(hz)`: creates the timer daemon (if enabled) and idle-task contexts,
  starts the scheduler, registers the cross-core handler and current core's
  tick timer, selects the first task, releases the lock, and switches from
  the bootstrap context. It does not return to the caller.
- `start_secondary()`: called on core 1 after `start` on core 0; registers
  core 1's cross-core/tick handlers, selects core 1's task, and switches from
  core 1's bootstrap context. Returns `false` until the primary `start` has
  completed; the boot/secondary entry can retry.
- `spawn(name, stack_depth, priority, param, core_id, entry)`: creates the
  kernel task plus a wrapped target context (`user_task_entry`). Stack depths
  are FreeRTOS `StackType_t` words; the port converts them to bytes (`*4`,
  minimum 1024 bytes, cap `0xFFFF_FFF0`; `spawn` returns 0 for a depth above
  `0x3FFF_FFFC` words). `std.port.context_create` rounds the size up to
  16-byte alignment. The wrapper
  looks up the task's entry function, runs it with `param`, then self-deletes
  through `delete_task(0)` and halts if it somehow returns.
- `delete_task(task)`: deletes through the kernel; if the kernel actually
  deallocated the task (not self/other-core running), the target context is
  destroyed immediately. Self/other-core deletions enter the termination list
  and are reaped (context destroyed) by the idle task.
- Idle and timer-daemon task entries call `Kernel.idle_step` and
  `TimerService.process`/`daemon_wait_attempt`, switch only after releasing
  the lock, and reap terminated contexts.
- `yield_now`, `delay`, `delay_until`, `current_task`, `suspend_task`,
  `resume_task`, `resume_from_isr`, `send_crosscore_yield`, `halt`.
- `select_initial_locked` forces the first switch from a bootstrap context even
  when the kernel's current task id already names the selected task.

### Blocking wrappers

The port exposes FreeRTOS-style wrappers over the pure kernel's
`*_attempt`/continuation APIs:

- Queues: `queue_send`, `queue_receive`, `queue_peek`, `queue_take`,
  `queue_take_recursive`, `queue_give`, `queue_give_recursive`, and
  `*_from_isr` variants.
- Event groups: `event_set_bits`, `event_clear_bits`, `event_wait_bits`,
  `event_sync`, `event_set_bits_from_isr`.
- Stream/message buffers: `stream_send`, `stream_receive`,
  `stream_send_from_isr`, `stream_receive_from_isr`.
- Notifications: `notify_task`, `notify_task_from_isr`, `notify_wait`,
  `notify_take`.
- Timers: `timer_create`, `timer_start`, `timer_reset`, `timer_stop`,
  `timer_change_period`, `timer_delete`, `timer_is_active`, timer-id/reload/
  period/expiry accessors.

Blocking wrappers retry the kernel attempt after each resume with the
returned `WaitContinuation`, preserving timeout state; one-shot waits use the
kernel `*_finish` calls after resuming. Timer callbacks and pended calls run in
the daemon task after the lock is released; as in FreeRTOS, a callback must not
issue a blocking timer command that waits on the daemon itself.

### Interrupt handlers

- `*_from_isr` wrappers mask local interrupts before taking the kernel lock
  and restore them before returning. They are still intended for ISR context;
  masking prevents a same-core tick ISR from deadlocking if a task calls one
  incorrectly.
- `tick_isr` (IRAM section): takes the lock, sets the active core, calls
  `Kernel.tick_increment` (kernel internally treats core 1 as tick observer),
  kicks the other core if needed, selects the next task when a switch is
  required, releases the lock, and requests the switch through
  `std.port.context_request_switch_from_isr`.
- IRQ numbering (platform/runtime `a6a2410`): tick core 0 = CPU IRQ 6, tick
  core 1 = CPU IRQ 15, cross-core software interrupt = CPU IRQ 0. The port
  passes handlers through `std.port.tick_timer_start` /
  `register_crosscore_handler` and does not hardcode old 8/9 numbers; those
  IRQs are reserved and `runtime.irq_route` rejects them.
- `crosscore_isr` (IRAM section): takes the lock, checks
  `yield_pending_core(core)`, selects and requests a switch if pending,
  releases the lock.

## Build and verification

Building/integrating the port requires the target-branch compiler and sealed
std store (release `~/.blood/bin/blood` 0.0.23 lacks `std.port`/`@section`).
`package.blood` now loads `port/` unconditionally; do not use the release
compiler for this package.

```sh
BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev check .
BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev lint .
BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev test .
```

All pass: `ok: check`, `0 lint findings`, 78 tests. A consumer/app package
uses `purebloodedrtos` in `deps` and calls the API in namespace
`purebloodedrtos` (no `port` sub-namespace).

Note: in `/tmp/blood-dev` 01:43 the `--linker-script` flag appears ignored
(an invalid path is accepted); the built-in default esp32s3 script is already
split I/D (vectors/text IRAM, rodata/data/bss/stack DRAM, `__stack_top =
0x3FCDB700`, 64K main-stack reserve, 64 KiB static heap in that revision; the
final `4591fcde` runtime uses full IRAM/DRAM, 32K stack top `0x3FCF0000`, 32 KiB
heap). For larger probes,
`--opt=s` shrinks code/data enough to satisfy the default script's
`stack overlaps .bss` assertion; check `readelf -S` after linking. Reported to
target.

Target build with target 0d5f9685:

```sh
BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev build --target esp32s3 purebloodedrtos.main -o portprobe.elf
BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev build --target esp32s3 --emit staticlib purebloodedrtos.main -o libportprobe.a
```

Both pass: `portprobe.elf` is an 88,848-byte 32-bit Xtensa statically linked
ELF; `libportprobe.a` is 1,208,284 bytes. The probe uses `init(Config)`,
`spawn(...)`, and `current_task()`, exercising root setup, task context
creation, and @section ISR/task entries. Target fixes required along the way:
`std.port.with_root` root-slice lowering, @section LLVM attribute ordering,
unit/noreturn result lowering (`std.target.halt`), and pure-Blood 64-bit
divide/mod helpers (`__udivdi3`/`__umoddi3`/`__divdi3`/`__moddi3`).

## Pending / coordination

- Target build check/lint/ELF/staticlib now pass on target 0d5f9685.
- Hardware/SMP execution: target vector/runtime dispatch landed (Xtensa IRAM
  vectors, ISR save/restore, tick CCOMPARE auto-rearm, cross-core IRQ0,
  deferred switch, syscall context switch) and split I/D linker fixed data
  alias. **Verified on device** in `rtos_probe2`: console output, `init`,
  `spawn` two tasks, context switch from bootstrap, task A yield -> task B,
  repeated task-context output, with bootloader/WorldFlip restored after.
  Core0 tick/blocking hardware run `rtos_probe4` also passed:
  `DELAY PASS` (delay(3) blocked then woke via CCOMPARE0 IRQ6 deferred
  switch), `QUEUE_TIMEOUT PASS` (empty queue receive with 3-tick timeout),
  `NOTIFY_WAKE PASS` (stored 0x1234 value), `SELF_IPI_SEND PASS` and
  `SELF_IPI_RECV PASS` (register_crosscore_handler + send_crosscore_yield(0)
  via FROM_CPU79->IRQ0 incremented a pinned-root counter), followed by
  repeated `RTOS PROBE4 PASS` with no reset loop. Caveat: task B notified
  task A before A reached `notify_wait`, so that line validated the stored
  notification path rather than a blocked notify wake.
  Follow-up single-core `rtos_probe5` (fixed probe callback: it receives the
  timer handle, not the user timer id) passed on device:
  `TIMER_CREATE PASS`, `TIMER_START PASS`, `NOTIFY_BLOCKED PASS` (task A
  entered `notify_wait` before task B ran; B delayed 2 ticks then notified
  0x5678), `TIMER_CALLBACK PASS` (5-tick one-shot timer daemon processed and
  invoked the deferred callback outside the spinlock, incrementing a pinned
  root counter), then `RTOS PROBE5 PASS` (18,984x) with no reset loop.
  Combined dual-core SMP probe `rtos_probe6` passed on device:
  `CORE0 TASK START`, `START_CORE1 PASS` (`std.port.start_core1(core1_entry)`),
  `CORE1 TASK START`, `CORE1 TICK PASS` (core1 `delay(3)` woke via core0
  CCOMPARE0 IRQ6 tick + crosscore IPI/IRQ0 deferred switch, core1 IRQ15 tick
  running), `CORE0 SAW C1 READY`, `CORE0 NOTIFY SENT`, `CORE1 CROSS PASS`
  (core0 `notify_task` -> port kick `send_crosscore_yield(1)` -> FROM_CPU80 ->
  IRQ0 core1 -> blocked `notify_wait` woke with 0x99), and concurrent
  `CORE1 SMP PASS` / `RTOS SMP PROBE PASS` output with no FAIL. Bootloader +
  WorldFlip were restored and WorldFlip boots (app init rc=0, LCD/touch/audio,
  ~53-57 fps). Core0+core1 port hardware verification is complete.
- Earlier (pre-fix) hardware attempts for the record: wrapped ELF at 0x0 was
  loaded by ROM (segments loaded, entry 0x4037002c) but produced no probe
  output and looped through TG0WDT resets.
  - Result limitation: this only proves ROM loaded/entered the image; it did
    not distinguish early startup failure from console output loss.
  - Likely console-loss causes in the probe (not yet verified on hardware):
    the probe re-enabled/reset the USB-Serial-JTAG peripheral after ROM had
    already configured it (possible host re-enumeration while early bytes were
    polled/dropped), wrote `WR_DONE` after every byte instead of once per
    string, and halted immediately so the un-fed TG0WDT reset the chip.
  - Next probe should leave ROM's USB-Serial-JTAG clock/reset/pads untouched
    (or use the proven `esp32s3.Console.UsbSerialJtag` layer), write bytes
    until free then flush once per string, print continuously rather than
    halting, and stage a console-only probe before the RTOS probe.
  - Second hardware run (console probe + minimal raw byte probes, including a
    528-byte image with no strings/heap/RTOS that writes bytes directly to USB
    registers) also produced no probe output before the TG0WDT reset loop.
    Target found the root cause on-device: IRAM `0x40370000..0x40378000` has
    no data alias; D/IRAM `0x403...` maps to data alias
    `0x3FC88000..0x3FCF0000`, so stack/data accesses in the `0x403...` alias
    trap with `EXCCAUSE=3`. Target/esp32s3 are fixing linkers and BootTarget
    stack top (`0x3FCDB700`); the port already delegates stack allocation to
    `std.port.context_create` and hardcodes no stack address.
  - Separate target compiler/linker issue observed: ESP32-S3 ELFs from both
    custom and default linker scripts contained no `.rodata` section; string
    literal pointers resolved past `.text` into `.bss`/unloaded RAM. Reported
    to target (affects string-based probes in port/esp32s3).
  - Third run after split I/D linker + target vector/runtime update:
    `console_probe.bin` at 0x0 printed continuous `CONSOLE PROBE ALIVE`;
    `rtos_probe2.bin` at 0x0 printed `RTOS PROBE START`, `INIT PASS`,
    `IRQ_REGISTER TRUE`, `SPAWN PASS`, `TASK_A`, `TASK_B`,
    `CONTEXT_SWITCH PASS`, and repeated `RTOS PROBE PASS` with no reset loop.
    This verifies target root init, task context creation for two tasks/idle,
    bootstrap context switch, task A yield to task B through the target
    syscall-based context switch, task entry wrapper/delete-safe exit, and
    USB-Serial-JTAG output from task context. Tick-driven blocking/delay,
    cross-core SMP, and timer callbacks were not exercised by this probe.
    Bootloader/partition region and `world_flip.bin` at 0x10000 were restored
    and WorldFlip verified booting.
  - Logs: `/private/var/folders/vc/fqdr_ztd7h7g6l5tl1sdzh5m0000gn/T/opencode/rtos-hwprobe/`
    (first run), `rtos-consoleprobe/` (`console_capture2.bin`),
    `rtos-rawconsole/`, `rtos-rawconsole2/`, `rtos-hwprobe2/`
    (`rtos_probe2_capture.bin`, `third_boot_backup.bin`,
    `worldflip_restore_capture2.bin`). All runs restored bootloader/partition
    region + `world_flip.bin` at 0x10000 and verified WorldFlip booted.
- Compiler/std merge: `port/` is now loaded unconditionally in
  `package.blood`; the target-branch compiler/store is required until
  `std.port`/`std.target`/`@section` reach the released compiler.
- Shared app state: multi-slot roots let app/platform pieces pin their own
  state roots; `RtosState` is found by type with `find_root<RtosState>()`.
- SMP: dual-core logic is implemented (per-core bootstrap/`start_secondary`,
  spinlock, cross-core kick, tick observer on core 1) but needs target
  runtime/hardware verification when target tick/cross-core dispatch lands.
- Hardware testing requires a coordinator hardware lease and backup per
  `resources/hardware.md`; no board access has been requested yet.
