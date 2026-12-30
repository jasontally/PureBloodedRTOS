# Architecture review 2 — capability-checked runtime.Memory

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh review).

## Verdict: APPROVE WITH NOTES

`runtime/memory.blood` adds the `Memory` capability service and `Memory.Live`
layer over `std.mem.AddressedMemory`; `Memory.open` validates fixed ranges
against the root's `std.mem.MemoryMap` and returns non-forgeable
`std.mem.OwnedMemory` handles. Slice methods borrow the handle (`from { m }`).
No FFI or `std.Unsafe` is required in callers.

Findings:
- Medium (in std, outside platform scope, fixed before shipping):
  `OwnedMemory` word slices needed base alignment; fixed in
  `blood-target/std/mem.blood` with `requires m.base % 4 == 0 && m.bytes % 4 == 0`.
- Low `runtime/docs/interface.md`: validation wording tightened to state that
  `open` validates map range/alignment and word slices require 4-byte alignment.
- Low `runtime/runtime_tests.blood`: trailing blank line removed.

Files/ranges read:
- `runtime/memory.blood`: 1-28 (new)
- `runtime/docs/interface.md`: memory section
- `runtime/runtime_tests.blood`: memory capability test
- `blood-target/std/mem.blood`: 90-222 (context)
- Skill file: 1-219

Validation: `blood check runtime/` ok; `runtime/runtime_tests.blood` 14/14
passed; `blood lint runtime/` 0 findings.
