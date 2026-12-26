# Architecture review 3 — stack_bytes word-to-bytes port fix

Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) via the
project review gate. Scope: `port/esp32s3.blood` `stack_bytes` change
(FreeRTOS `StackType_t` words → target `std.port.context_create` bytes) and
associated probe5 docs.

## Findings and resolution

| # | Severity | File:line | Finding | Resolution |
|---|---|---|---|---|
| 1 | medium | `port/esp32s3.blood` `stack_bytes` | 4× stack bytes per task; heap budget not documented/checked. | Documented budget in `docs/port.md` "Stack budget": `sum(depth_words)*4 + metadata <= 64 KiB` target heap; probe5c total 25,600 bytes for A/B/daemon/idle stacks fits. |
| 2 | low | `spawn` cap | Cap silently clamped depths above ~4 GiB bytes. | Added `MAX_STACK_BYTES`/`MAX_STACK_WORDS`; public `spawn` now returns 0 immediately when `stack_depth > MAX_STACK_WORDS`; internal config callers keep defensive clamp. |
| 3 | low | `stack_bytes` alignment | Port yields multiple of 4; target alignment not stated here. | Confirmed target `std.port.context_create` rounds up to 16-byte alignment; documented in port comment and docs/port.md. |
| 4 | low | `stack_bytes` tests | No host test because `port/` is unloaded on release compiler. | Documented in `docs/port.md` that conversion is exercised by target probes (probe5c with 8192-byte task/daemon stacks and 1024-byte idle); host gate remains kernel-only. |

Correctness confirmed by reviewer: u64 widening prevents multiply overflow;
floor/cap order correct; call site uses `stack_bytes(stack_depth)`; kernel
`stack_high_water` stays in FreeRTOS words; probe4/probe5 docs match logs and
callback-argument caveat is accurate.

## Verdict

Initial verdict: **pass** with one medium (docs/budget) and three low findings.
All addressed in code/docs; no blocker or high finding. Host gate at review
close: check ok, lint 0 findings, 78 tests passed. Target check/lint pass with
port loaded. `docs/reviews/arch-review-2.md` remains the port architecture
pass; core1/SMP hardware verification remains open pending target
`std.port.start_core1`.
Final verdict: **pass**.

Post-review target update: final runtime `4591fcde` (compiler/store 02:16)
reduced reserves for WorldFlip (heap 32 KiB, ISR stacks 8 KiB total, core1
stack 8 KiB, emutls 4 KiB; default stack top `0x3FCF0000`). Current stack
budget in `docs/port.md` is updated to the 32 KiB heap; probe6 uses 18,432
stack bytes. This is a target-reserve change, not a port logic change.
