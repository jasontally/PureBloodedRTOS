# Architecture review 2 — ESP32-S3 port

Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`), via the project
review gate. Scope: `port/esp32s3.blood`, port-related kernel callback deferral
changes in `scheduler.blood`/`timers.blood`, tests, and port docs
(`docs/port.md`, `docs/gaps.md`, `docs/differences.md`). Reviewer read
`/Users/jtally/.blood/default/share/skill/SKILL.md`, the target contract
(`/Users/jtally/blood/blood-target/docs/pureblooded-target.md`,
`std/port.blood`), and the kernel modules.

## Round 1 findings and resolution

| # | Severity | File:line | Finding | Resolution |
|---|---|---|---|---|
| 1 | high | `port/esp32s3.blood` timer_task_entry | Timer callbacks/pended calls ran under the kernel spinlock; any RTOS call in a callback deadlocked. | `TimerService` gained `set_defer_callbacks`/`take_deferred`/`deferred_count`; port `init` enables deferral, daemon processes under lock then `drain_timer_callbacks()` invokes callbacks outside the lock; stats updated in `take_deferred`. Test `deferred timer and pended callbacks run on take_deferred`. |
| 2 | high | `port/esp32s3.blood` idle_task_entry | Idle hook ran under the spinlock, same deadlock risk. | `Kernel.take_idle_hook()` and `Kernel.idle_yield_check()` split hook from reap/yield; port reaps under lock, releases, drains TLS, calls hook with interrupts enabled, then re-locks for yield/select. Test `deferred tick and idle hooks return callbacks`. |
| 3 | medium | `with_rtos` | Public closure allowed reentering port APIs while holding the spinlock. | Renamed `with_rtos_setup`, documented setup-only/non-reentrant; public only so setup/app code can construct kernel objects through the root. Retained as accepted low finding. |
| 4 | medium | `notify_take` `.None` | `.None` path returned 0 without finish; unclear if timeout could produce it. | Confirmed in `scheduler.blood`: `.None` only means invalid notification index; no wait/finish entered. Comment added. |
| 5 | low | `event_clear_bits` | Did not set active core. | Now sets active core under lock. |

Additional fixes made in the same pass: tick hook invocation moved outside
the lock via `Kernel.tick_increment_deferred`; TLS delete callbacks defer via
`Kernel.set_defer_tls_delete`/`take_deferred_tls` and drain outside the lock;
first bootstrap switch forces a switch with `select_initial_locked`; deleted
running tasks are marked zombies and their contexts destroyed in `after_switch`
on the owning core, with idle reaping skipping zombie contexts; task entries
deleted before first run leave via `abandon_deleted_task`.

## Round 2 findings and resolution

| # | Severity | File:line | Finding | Resolution |
|---|---|---|---|---|
| A | high | `port/esp32s3.blood` zombie path | Hypothetical id reuse could destroy a new task's context and later destroy a live stack. | Kernel ids are monotonic and never reused (host test `task ids are monotonic and never reused after reap`). Hardened anyway: `Zombie` stores the exact `ContextId`; `after_switch` destroys `z.ctx` directly and clears table slots only if still `z.ctx`; `register_context` skips destroying a zombie slot; `destroy_context_slot` skips zombies; current-task zombie is kept until it leaves. |
| B | low | `with_rtos_setup` | Rule documented, not enforced. | Accepted low; documented non-reentrant setup-only accessor. |
| C | low | `delete_task` | TLS delete callbacks ran with interrupts masked. | `delete_task` unlocks and restores interrupts before `drain_deferred_tls()`, then re-locks to select/switch. |
| D | low | zombie cleanup latency | Zombie context freed only on owning core's next switch. | External delete already kicks owning core; self-delete switches immediately; ceiling documented in `docs/port.md`. |
| E | low | `tick_isr` hook re-lock | Cross-core kick missing after hook. | Added `kick_other_core_locked` in the re-lock block. |

## Round 3 (final) findings

| # | Severity | File:line | Finding | Resolution |
|---|---|---|---|---|
| F | low | `abandon_deleted_task` | `.None` fallback leaves zombie until next switch. | Idle guarantees a next task when scheduler is running; fallback comment added; halt leaves zombie for next switch. |
| G | low | target gate | Target `esp32s3` build/hardware run not yet executed; `std.port.with_root` lowering fix still landing in target piece and latest std-store seal did not certify clean. | Target gate stays open; tracked in `docs/port.md`/`docs/gaps.md`; no blocker/high finding in this repo. |

## Verdict

Findings 1, 2, 4, 5, A, C, D, E closed; 3/B accepted low;
F/G low/open target gate. Host gate at review close:
`blood check` ok, `blood lint` 0 findings, `blood test` 78 passed,
`blood build` ok. Target branch compile/build verification remains pending
on the target piece (std.port lowering/target store), so the port is not
claimed to run on hardware yet.

Reviewer verdict: **pass** for host-verifiable code; target-branch build gate
must be run before hardware/target shipping.
