# Deliberate differences from FreeRTOS

Each entry is forced by a Blood language rule or project standard. No entry
here relaxes the pure-Blood rule: the kernel, port, platform, drivers, BSP,
and firmware contain no C, assembly, FFI, or other-language shims. Hardware
access and context switches use Blood compiler and standard-library primitives
(`std.hw`, `std.target`, `std.port`, `@section`), not foreign code. Behavior
follows the reference kernel unless a Blood rule forces a difference.

Entries that mix a benefit with a cost (for example, safer handles that cost a
table lookup) are in the beneficial section with the cost called out, ranked
by their positive impact. Pure caveats are in the second section, ranked by
their negative impact.

## Beneficial differences (most impactful first)

1. **Stable integer handles instead of raw pointers.** (Security and
   correctness.) Blood has no raw pointers or self-referential structs. TCBs,
   timers, lists, queues, and event groups are addressed by typed `u32`
   handles stored in kernel-owned tables; list links are node indices. This
   preserves list ordering, O(1) removal, and state transitions. Using an
   invalid or freed handle traps instead of being undefined behavior
   (FreeRTOS asserts or corrupts memory). Handle `0` is absent/NULL. A Blood
   `TaskHandle` is a `TaskId`, not a TCB address, so pointer-identity and
   debugger-address uses differ. Cost: handle resolution is a table lookup
   rather than a pointer dereference.

2. **Explicit kernel value instead of global mutable state.** (Security and
   correctness.) FreeRTOS keeps `pxCurrentTCBs`, ready/delayed lists, tick
   count, idle handles, and timer state in file-scope globals. Blood has no
   mutable global variables, so there is no shared global kernel state to
   corrupt or race on. The kernel is an owned `Kernel` value, and kernel
   objects are passed by value/handle. This changes call syntax (methods on
   the kernel and objects, e.g. `kernel.create_task(...)`,
   `queue.send(mut kernel, ...)`), not scheduling or synchronization
   semantics. It also allows independent kernel instances in tests.

3. **No C runtime, newlib reentrancy, or FFI integration.** (Security,
   correctness, and portability.) ESP-IDF FreeRTOS embeds newlib `_reent`
   blocks, C runtime TLS, and printf/malloc integration. This stack is
   zero-FFI at every layer: there is no C runtime or foreign interface to
   expose, no shared C TLS state to corrupt, and no C/assembly shim in the
   kernel or port. Applications reach fixed platform memory only through the
   capability-checked `runtime.Memory` / `std.mem.OwnedMemory` API over a
   root-owned `std.mem.MemoryMap` (no `ffi: Ffi` manifest entry, no `std.Unsafe`
   or `std.ffi.ForeignBuf`). Blood's own TLS and context metadata belong to the
   port and Blood runtime. The `configUSE_NEWLIB_REENTRANT`, C runtime TLS
   block, and newlib reent tests are not applicable; the Blood equivalent is
   port task context/TLS (and compiler-provided per-task state where needed).
   Cost: C-runtime integration APIs are absent by design.

4. **Kernel core is passive; ports perform context switches in pure Blood.**
   (Correctness, testability, and portability.) FreeRTOS APIs call port
   yield/context-switch code from inside the C functions. Here the kernel core
   performs all state changes and returns a `Blocked`/yield request; the
   port/API runner switches the task and retries blocking operations.
   Observable API semantics, blocking reasons, timeouts, priority
   inheritance, and wake order are preserved. On ESP32-S3 the port
   (`port/esp32s3.blood`) uses `std.port` contexts and emits blocking wrappers
   that hide the attempt/continuation split. The compiler-owned context
   switch and trampolines live in the pure-Blood target support, not in an
   FFI or assembly shim.

5. **ESP-IDF SMP/dual-core behavior is modeled and verified on ESP32-S3.**
   (Correctness.) The pure kernel implements the dual-core scheduling rules
   (affinity, per-core current/pending/suspend/yield/idle, tick on core 0,
   cross-core yield) and tests them deterministically. The ESP32-S3 port
   implements per-core startup, a cross-core root spinlock, tick observation
   on core 1, and cross-core yield kicks against `std.port`; these paths are
   verified on ESP32-S3 hardware. Hardware-only FreeRTOS tests
   (FPU/PIE/DSP/watchpoints/spinlock timing/tickless idle) are not ported.
   Platform coverage: ESP32-S3 (Xtensa LX7) and ESP32-C6 (single-core RISC-V
   RV32IMAC) are verified on hardware, and the shared port runs on QEMU RISC-V
   machines rank 1-12 in `../../docs/qemu-riscv-platforms.md`.

6. **Typed queues instead of raw byte buffers.** (Type and memory safety.)
   Blood is statically typed and has no untyped memory copy/void pointer.
   `Queue<T>` stores values of `T` with copy semantics (`T` must be `Copy`,
   matching FreeRTOS's byte copy behavior). A queue created for an item size
   of `sizeof(T)` maps to `Queue<T>`; `Queue<()>`/semaphore types cover
   zero-size items. Queues still hold copies, not references, with the same
   length/count/front/back/overwrite behavior. Queue sets use immutable queue
   ids (`Queue.id`) instead of handle pointers; select returns the member
   queue id. Task-context stream/message receive calls return owned `Vec<u8>`
   bytes instead of copying into caller output pointers; the ISR receive call
   writes into a caller-supplied `mut [u8]` buffer with no allocation in
   interrupt context, matching the reference output-buffer API. Cost: raw
   untyped byte queues are not provided; use a byte array or byte element
   type, and task-context stream receives allocate.

7. **Typed event-wait/read/write results and explicit attempt/finish steps.**
   (Correctness and testability.) FreeRTOS blocking calls are single C
   functions that yield internally. The pure kernel exposes `*_attempt` steps
   that return `Blocked` and a continuation; after the port resumes the task,
   `*_finish` (event groups, notifications) or a retry with the continuation
   (queues, stream buffers, queue sets) completes the API semantics.
   Convenience `*_now`/`*_try` methods cover zero-timeout and ISR/nonblocking
   paths. The port/API runner is responsible for yielding when an attempt
   returns `Blocked`. Cost: callers see more than one step for blocking
   operations, though the port wrappers hide this for normal task calls.

8. **Event-group set/clear from ISR applies immediately.** (Latency and
   performance.) FreeRTOS `xEventGroupSetBitsFromISR` /
   `xEventGroupClearBitsFromISR` queue a pended callback on the timer command
   queue, so the bits change when the daemon runs. A pure-Blood event group is
   an owned value with no stable address to pass through a captureless pended
   callback, and there is no global timer service; the kernel applies ISR
   set/clear directly under the event-group critical section and reports the
   call-local woken flag. The resulting bit values, wait wakeups, and
   timeout/clear semantics match; only the deferral to the daemon task differs
   and no timer service is required. Cost: ISR timing differs from FreeRTOS's
   deferred path (bits are visible sooner).

9. **No FreeRTOS heap allocator.** (Security and ownership.) FreeRTOS ships
   heap implementations and ESP-IDF wraps `heap_caps`. Blood objects use
   Blood's own allocator and ownership; memory-caps (`*WithCaps`) APIs that
   select heap capabilities do not apply. The public create/delete surface
   exists where semantically meaningful; capability selection is a
   port/allocation concern outside the pure kernel. Cost: ESP-IDF-specific
   heap-capability selection APIs are not available.

10. **Task/queue/timer handles and system snapshots are values, not memory.**
    (Memory safety.) `xTaskGetSystemState`/`vTaskGetInfo` return Blood
    `TaskStatus` records in a `Vec` instead of filling caller arrays;
    `vTaskList` returns a `str`. Static-buffer getters return availability/ids
    rather than raw C pointers, and memory-caps creation APIs map to ordinary
    creation because Blood owns allocation. Idle/timer task memory callbacks
    are not needed. Cost: snapshots allocate a `Vec` rather than writing into
    a caller-provided buffer.

11. **Timer callback observability and preallocated ISR slots.** (Diagnostics
    and interrupt safety.) Timer callbacks are `fn(u32) -> ()` and pended
    callbacks are `fn(u32, u32) -> ()`, so they cannot capture local test
    counters. The `TimerService` records callback/invocation counters and last
    parameters for tests and diagnostics (`callbacks_invoked`,
    `last_callback_timer`, `pending_invocations`, `last_pending_p1/p2`). These
    do not change timer behavior or the callback signature convention; timer
    callbacks receive the `u32` timer handle (the separate `u64` timer id is
    read with `get_timer_id`, matching `pvTimerGetTimerID`). Timer command
    convenience calls (`start`, `reset`, `stop`, `change_period`,
    `delete_timer`, `pend_function_call`) are nonblocking and require
    `ticks_to_wait == 0`; a nonzero wait traps instead of being silently
    ignored. The `*_attempt` timer command methods (and
    `generic_command_attempt`) return a blocking continuation for a full timer
    command queue, preserving FreeRTOS's wait behavior, and the ESP32-S3 port
    `timer_start`/`reset`/`stop`/`change_period`/`delete` wrappers drive that
    continuation to completion. Pended-callback slots are preallocated to the
    timer queue capacity and reused after invocation or failed send, so the
    ISR path never grows a vector. Cost: convenience calls reject nonzero
    waits, and callbacks cannot capture local state.

12. **Allocation failure traps instead of returning NULL/error code.**
    (Fail-closed correctness.) Blood's standard collections allocate with a
    trap on failure and have no fallible reserve/grow API in the installed
    standard library. Creation calls therefore return live handles/objects
    and cannot return `errCOULD_NOT_ALLOCATE_REQUIRED_MEMORY`/NULL for
    allocation exhaustion. Configuration errors that FreeRTOS asserts
    (priority out of range, zero queue length, invalid queue set membership)
    trap as well. Buffer-full/timeout/empty/delete behavior is unchanged.
    Cost: callers cannot recover from allocation exhaustion or configuration
    errors at run time; where a Blood fallible allocator becomes available,
    these can return the same failure codes.

13. **Mutex give from ISR and SMP sleep status fail closed.** (Correctness.)
    `Queue.give_from_isr` on a held mutex/recursive mutex traps (the reference
    `configASSERT`s only when a holder exists); `Queue.send_from_isr` rejects
    mutex types because ISR context cannot disinherit a holder. On SMP,
    `sleep_mode_status` excludes all per-core idle tasks, whereas the
    reference subtracts a constant 1 even on SMP; `exit_critical` traps on an
    unbalanced exit instead of silently ignoring it. Cost: code that relied
    on a silent unbalanced exit or non-holder give traps; align call sites
    with the reference contract.

14. **ESP-IDF SMP/dual-core spinlocks and fail-closed critical sections.**
    (Concurrency safety.) Pure kernel state operations are atomic in the
    sequential model; the SMP scheduler/per-core rules are modeled. The
    ESP32-S3 port masks local interrupts with `std.port.interrupt_save` and
    serializes root access with one `std.sync.Atomic<u32>` spinlock in
    `RtosState`, releasing it before context switches and ISR exit.
    Cross-core IPI delivery and hardware spin timing are verified on
    ESP32-S3; hardware-only spinlock timing tests are not ported. A held
    mutex give from a non-owner traps in Blood (the reference generic send
    does not assert holder identity; recursive give returns failure for a
    non-holder). Cost: the single root spinlock adds contention compared with
    lock-free per-object paths, and misuse traps instead of silently
    continuing.

15. **Debug/formatting helpers may return Blood strings.** (Memory safety.)
    `vTaskList`/`vTaskGetRunTimeStats` write into C caller buffers in
    FreeRTOS. The Blood kernel exposes the same information as structured
    records/strings for safe ownership; buffered output is a thin formatter.
    Trace macros and kernel-aware-debugger memory layouts (TCB/list offsets)
    do not apply to Blood data structures. Cost: C-style debugger plugins and
    trace macros that inspect raw kernel memory do not work unchanged.

16. **Task application tag and invalid timer handles fail closed.**
    (Correctness.) Blood function values are not nullable, so
    `Kernel.get_task_application_tag` returns the no-op hook when a task has no
    application tag instead of FreeRTOS's NULL; `call_task_application_hook`
    reports `PD_FAIL` when unset. A deleted timer handle is invalid, and timer
    getters trap on invalid handles (matching the stable-handle rule in item
    1); deletion is verified by stopping callbacks and timer id ordering
    rather than probing the dead handle. The daemon ignores any queued
    START/RESET/CHANGE_PERIOD command for a timer already marked deleted, and
    daemon wait reports WorkReady when the timer command queue is non-empty.
    Cost: callers cannot probe a deleted timer handle or compare an unset tag
    with NULL.

## Caveats (most impactful first)

1. **Platform coverage.** The kernel and ports are verified on the Waveshare
   ESP32-S3-Touch-LCD-1.85C board (dual-core Xtensa LX7) and the Waveshare
   ESP32-C6-Touch-AMOLED-1.8 V2 board (single-core 32-bit RISC-V, RV32IMAC),
   and on the QEMU RISC-V machines listed in
   `../../docs/qemu-riscv-platforms.md`.
   The C6 probe runs single-core with timers enabled and wakes from a timer
   daemon callback, not a separate hardware peripheral ISR path.

2. **Function pointers for callbacks are captureless.** (API ergonomics.)
   Blood stored function values (`fn(...)`) cannot capture outer state. Task
   entry functions take an opaque port context/parameter; timer callbacks have
   the FreeRTOS shape `callback(timer_id)` and must use kernel/port state or
   their timer id rather than a closure capture. Test callbacks that need to
   record calls use the kernel's callback observation or a port-provided
   callback service. Hook callbacks (idle/tick/task tag/TLS deletion) follow
   the same captureless rule. Workaround: pass state through the task
   parameter, timer id, or pinned root/port context.

3. **Queue set notification when the set is full is dropped.** A member queue
   send still stores its item when its queue set has no event space; the set
   notification returns false and is not queued. FreeRTOS's `configASSERT`
   requires the set to have space in this path. Blood tracks the drop as a
   false return so the member send remains usable; consumers must size the
   set for the maximum concurrent ready members or handle the false return.
