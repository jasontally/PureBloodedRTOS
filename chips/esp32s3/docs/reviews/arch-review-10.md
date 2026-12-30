# Architecture review 10 — generic level-triggered interrupt routing model

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh read-only session).
Scope: `interrupts.blood` 60-228, `live_tests.blood` 390-440.

## Verdict: APPROVE WITH NOTES

Added generic level IRQ model: `irq_map_addr`/`irq_route_core`/`irq_unroute_core`
select core 0/1 map registers (core1 +0x800), reject reserved CPU IRQs 0/6/15;
`LevelIrqGroup` stores shared sources, routes/unroutes, enables/disables, acks
CPU IRQ, and `service` invokes enabled handlers for pending status sources.
Tests cover map addresses for both cores, route/unroute and invalid/reserved
rejections, group constructor validation, shared add/remove, enable/disable,
and empty service. Host gate: check ok, lint 0, 21 tests passed, 0 failed.

Notes: pending-source service call in a host unit test triggers a Blood host
LLVM lowering error (`undefined value %r_1`); add/remove/enable/disable and
empty service are tested, and the pending service path is reviewed by inspection.
`enable_source`/`disable_source` share a benign scan; doc wording corrected.

## Follow-up — compiler fix and runnable pending/ack/disable coverage

Fixed host lowering in blood-target compiler (`arch-review-4.md`) and added
`CpuIrqControl` service seam (`CpuIrqControl.Esp32` clears Intclear; tests use
`CpuIrqControl.Test`) so `ack_cpu_irq` is testable on host. New
`level_irq_tests.blood` covers shared-source pending dispatch (2 sources),
ack/disable/no-service/re-enable lifecycle, remove/unroute, and core-1 map
window/shared CPU IRQ. Gates with `/tmp/blood-dev-new` + new store:
check ok, lint 0, 26 tests passed, 0 failed.
