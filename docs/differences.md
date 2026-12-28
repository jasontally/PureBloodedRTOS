# Deliberate differences from FreeRTOS

Each entry is forced by a Blood language rule or project standard. No entry
here relaxes the no-C/no-assembly/no-FFI rule.

1. **Explicit kernel value instead of global mutable state.**
   FreeRTOS keeps `pxCurrentTCBs`, ready/delayed lists, tick count, idle
   handles, and timer state in file-scope globals. Blood has no mutable global
   variables. The kernel is an owned `Kernel` value, and kernel objects are
   passed by value/handle. This changes call syntax (methods on the kernel and
   objects, e.g. `kernel.create_task(...)`, `queue.send(mut kernel, ...)`),
   not scheduling or synchronization semantics. It also allows independent
   kernel instances in tests.

2. **Stable integer handles instead of raw pointers.**
   Blood has no raw pointers or self-referential structs. TCBs, timers, lists,
   queues, and event groups are addressed by typed u32 handles stored in
   kernel-owned tables; list links are node indices. This preserves list
   ordering, O(1) removal, and state transitions. Using an invalid or freed
   handle traps instead of being undefined behavior (FreeRTOS asserts or
   corrupts memory). Handle 0 is absent/NULL. A Blood `TaskHandle` is a
   `TaskId`, not a TCB address, so pointer-identity/debugger-address uses
   differ.

3. **Kernel core is passive; ports perform context switches.**
   FreeRTOS APIs call port yield/context-switch code from inside the C
   functions. Pure Blood has no inline assembly or stack/register switch
   primitive yet (see `gaps.md`). The kernel core performs all state changes
   and returns a `Blocked`/yield request; the port/API runner switches the
   task and retries blocking operations. Observable API semantics, blocking
   reasons, timeouts, priority inheritance, and wake order are preserved. On
   ESP32-S3 the port (`port/esp32s3.blood`) uses `std.port` contexts and
   emits blocking wrappers that hide the attempt/continuation split; the
   compiler-owned context switch/trampolines live in the target branch rather
   than an FFI/assembly shim.

4. **Typed queues instead of raw byte buffers.**
   Blood is statically typed and has no untyped memory copy/void pointer.
   `Queue<T>` stores values of `T` with copy semantics (T must be Copy,
   matching FreeRTOS's byte copy behavior). A queue created for an item size
   of `sizeof(T)` maps to `Queue<T>`; `Queue<()>`/semaphore types cover
   zero-size items. Raw untyped byte queues are not provided; use a byte array
   or byte element type. Queues still hold copies, not references, with the
   same length/count/front/back/overwrite behavior. Queue sets use immutable
   queue ids (`Queue.id`) instead of handle pointers; select returns the
   member queue id. Task-context stream/message receive calls return owned
   `Vec<u8>` bytes instead of copying into caller output pointers; the ISR
   receive call writes into a caller-supplied `mut [u8]` buffer with no
   allocation in interrupt context, matching the reference output-buffer API.

5. **Allocation failure traps instead of returning NULL/error code.**
   Blood's standard collections allocate with a trap on failure and have no
   fallible reserve/grow API in the installed standard library. Creation
   calls therefore return live handles/objects and cannot return
   `errCOULD_NOT_ALLOCATE_REQUIRED_MEMORY`/NULL for allocation exhaustion.
   Configuration errors that FreeRTOS asserts (priority out of range, zero
   queue length, invalid queue set membership) trap as well. Where a Blood
   fallible allocator becomes available, these can return the same failure
   codes. Buffer-full/timeout/empty/delete behavior is unchanged.

6. **Function pointers for callbacks are captureless.**
   Blood stored function values (`fn(...)`) cannot capture outer state. Task
   entry functions take an opaque port context/parameter; timer callbacks have
   the FreeRTOS shape `callback(timer_id)` and must use kernel/port state or
   their timer id rather than a closure capture. Test callbacks that need to
   record calls use the kernel's callback observation or a port-provided
   callback service. Hook callbacks (idle/tick/task tag/TLS deletion) follow
   the same captureless rule.

7. **No C runtime/newlib reentrancy integration.**
   ESP-IDF FreeRTOS embeds newlib `_reent` blocks, C runtime TLS, and
   printf/malloc integration. A pure-Blood kernel has no C runtime or FFI;
   Blood's own TLS/context metadata belongs to the port and Blood runtime.
   The `configUSE_NEWLIB_REENTRANT`, C runtime TLS block, and newlib reent
   tests are not applicable; the Blood equivalent is port task context/TLS
   (if/when the compiler provides per-task TLS).

8. **No FreeRTOS heap allocator.**
   FreeRTOS ships heap implementations and ESP-IDF wraps heap_caps. Blood
   objects use Blood's own allocator and ownership; memory-caps (`*WithCaps`)
   APIs that select heap capabilities do not apply. The public create/delete
   surface exists where semantically meaningful; capability selection is a
   port/allocation concern outside the pure kernel.

9. **ESP-IDF SMP/dual-core behavior is modeled; hardware execution is not yet
   claimed.**
   The pure kernel implements the dual-core scheduling rules (affinity,
   per-core current/pending/suspend/yield/idle, tick on core 0, cross-core
   yield) and tests them deterministically. The ESP32-S3 port implements
   per-core startup, a cross-core root spinlock, tick observation on core 1,
   and cross-core yield kicks against `std.port`; hardware/target execution
   awaits target ISR/tick/cross-core dispatch and lowering verification (see
   `gaps.md`). Hardware-only tests (FPU/PIE/DSP/watchpoints/spinlock timing/
   tickless idle) require that execution. No C/assembly workaround exists.

10. **Debug/formatting helpers may return Blood strings.**
    `vTaskList`/`vTaskGetRunTimeStats` write into C caller buffers in
    FreeRTOS. The Blood kernel exposes the same information as structured
    records/strings for safe ownership; buffered output is a thin formatter.
    Trace macros and kernel-aware-debugger memory layouts (TCB/list offsets)
    do not apply to Blood data structures.

11. **Typed event-wait/read/write results and explicit attempt/finish steps.**
    FreeRTOS blocking calls are single C functions that yield internally.
    The pure kernel exposes `*_attempt` steps that return `Blocked` and a
    continuation; after the port resumes the task, `*_finish` (event groups,
    notifications) or a retry with the continuation (queues, stream buffers,
    queue sets) completes the API semantics. Convenience `*_now`/`*_try`
    methods cover zero-timeout and ISR/nonblocking paths. The port/API runner
    is responsible for yielding when an attempt returns `Blocked`.

12. **Timer callback observability and captureless callbacks.**
    Timer callbacks are `fn(u32) -> ()` and pended callbacks are
    `fn(u32, u32) -> ()`, so they cannot capture local test counters. The
    TimerService records callback/invocation counters and last parameters for
    tests and diagnostics (`callbacks_invoked`, `last_callback_timer`,
    `pending_invocations`, `last_pending_p1/p2`). These do not change timer
    behavior or the callback signature convention; timer callbacks receive the
    `u32` timer handle (the separate `u64` timer id is read with
    `get_timer_id`, matching `pvTimerGetTimerID`). Timer
    command convenience calls (`start`, `reset`, `stop`, `change_period`,
    `delete_timer`, `pend_function_call`) are nonblocking and require
    `ticks_to_wait == 0`; a nonzero wait traps instead of being silently
    ignored. The `*_attempt` timer command methods (and
    `generic_command_attempt`) return a blocking continuation for a full timer
    command queue, preserving FreeRTOS's wait behavior, and the ESP32-S3 port
    `timer_start`/`reset`/`stop`/`change_period`/`delete` wrappers drive that
    continuation to completion. Pended-callback slots are preallocated to the
    timer queue capacity and reused after invocation or failed send, so the ISR
    path never grows a vector.

13. **Task/queue/timer handles and system snapshots are values, not memory.**
    `xTaskGetSystemState`/`vTaskGetInfo` return Blood `TaskStatus` records in a
    `Vec` instead of filling caller arrays; `vTaskList` returns a `str`.
    Static-buffer getters return availability/ids rather than raw C pointers,
    and memory-caps creation APIs map to ordinary creation because Blood owns
    allocation. Idle/timer task memory callbacks are not needed.

14. **ESP-IDF SMP/dual-core spinlocks and compliance abort wrappers.**
    Pure kernel state operations are atomic in the sequential model; the SMP
    scheduler/per-core rules are modeled. The ESP32-S3 port masks local
    interrupts with `std.port.interrupt_save` and serializes root access with
    one `std.sync.Atomic<u32>` spinlock in `RtosState`, releasing it before
    context switches and ISR exit. Cross-core IPI delivery and hardware spin
    timing await target dispatch verification. A held mutex give from a
    non-owner traps in Blood (the reference generic send does not assert holder
    identity; recursive give returns failure for a non-holder).

15. **Event-group set/clear from ISR apply immediately instead of through the
    timer daemon.**
    FreeRTOS `xEventGroupSetBitsFromISR`/`xEventGroupClearBitsFromISR` queue a
    pended callback on the timer command queue, so the bits change when the
    daemon runs. A pure-Blood event group is an owned value with no stable
    address to pass through a captureless pended callback, and there is no
    global timer service; the kernel applies ISR set/clear directly under the
    event-group critical section and reports the call-local woken flag. The
    resulting bit values, wait wakeups, and timeout/clear semantics match; only
    the deferral to the daemon task differs and no timer service is required.

16. **Task application tag and invalid timer handles.**
    Blood function values are not nullable, so `Kernel.get_task_application_tag`
    returns the no-op hook when a task has no application tag instead of
    FreeRTOS's NULL; `call_task_application_hook` reports `PD_FAIL` when unset.
    A deleted timer handle is invalid, and timer getters trap on invalid handles
    (matching the stable-handle rule in item 2); deletion is verified by
    stopping callbacks and timer id ordering rather than probing the dead handle.
    The daemon ignores any queued START/RESET/CHANGE_PERIOD command for a timer
    already marked deleted, and daemon wait reports WorkReady when the timer
    command queue is non-empty.

17. **Queue set notification when the set is full is dropped.**
    A member queue send still stores its item when its queue set has no event
    space; the set notification returns false and is not queued. FreeRTOS's
    configASSERT requires the set to have space in this path. Blood tracks the
    drop as a false return so the member send remains usable; consumers should
    size the set for the maximum concurrent ready members.

18. **Mutex give from ISR and SMP sleep status.**
    `Queue.give_from_isr` on a held mutex/recursive mutex traps (the reference
    configASSERTs only when a holder exists); `Queue.send_from_isr` rejects
    mutex types because ISR context cannot disinherit a holder. On SMP,
    `sleep_mode_status` excludes all per-core idle tasks, whereas the reference
    subtracts a constant 1 even on SMP; `exit_critical` traps on an unbalanced
    exit instead of silently ignoring it.
