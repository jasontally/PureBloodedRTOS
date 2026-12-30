# runtime architecture review 1

Reviewer: opencode-go/claude-haiku-5-5#low (independent review agent)
Scope: `runtime/` package initial implementation (`platform.blood`, `thread.blood`,
`time.blood`, `heap.blood`, `console.blood`, `panic.blood`, `interrupts.blood`,
`startup.blood`, `runtime_tests.blood`, `docs/interface.md`).

## Round 1 verdict: CHANGES REQUESTED

| Severity | Finding | Resolution |
|---|---|---|
| High | `heap.blood:37,101-117`: `Heap` was `@derive(Copy)` and `alloc` did not check `FLAG_USED` on free-list nodes; a stale copy could hand out a used block. | Removed `Copy`; `Heap` carries a private `std.sync.Atomic<u32>` marker so it is affine single-owner. `alloc` now validates magic, `FLAG_USED`, and size before using a free-list node. |
| High | `interface.md`, `panic.blood`: doc claimed no heap in panic path, but `format_panic` interpolation allocates and `panic_oom` used it. | `panic_message`/`panic_oom` stream static text, `PanicKind.name()`, and `Console.write_u64` with no interpolation allocation. `format_panic` remains a log/test helper documented as allocating and unused by the panic path. |
| Medium | `heap.blood:126-161`: `free` mutated the header before validating the chain; accepted payload bytes with magic. | `free` now walks and validates the whole physical chain and confirms the block start is live before any write; false leaves the heap unchanged. |
| Medium | `heap.blood:194-219`: `check` did not detect a lost free block. | `check` counts free physical blocks and compares with free-list visits; test corrupts a link and asserts failure. |
| Medium | `interrupts.blood:6`: stale `Interrupts.Basic` reference. | Documented `InterruptTable` instead. |
| Medium | `interrupts.blood:17-21`: tick IRQ constants uncited. | Cited `blood-target/docs/pureblooded-target.md` (8/9 reserved/ configurable by target). |
| Medium | `console.blood`: split UTF-8 replaced whole write; stderr/stdout sharing undocumented. | Documented whole-character write requirement, binary placeholder, and shared stdout/stderr. |
| Medium | `time.blood`: `wall` returns monotonic time on UTC axis silently. | Documented not-UTC on `wall` and in interface; note `std.sys.Clock` signature cannot fail. |
| Low | `startup.blood:99-108`: PSRAM map could overflow/trap. | Added pure `psram_region_valid` (MMU bounds, external-RAM window, alignment) and required it in `map_psram_region`; test covers rejected cases. |
| Low | `panic.blood`: unused `PanicReport`. | Deleted type and interface mention. |
| Low | `runtime_tests.blood`: reset-release test left a question comment. | Test now asserts reset bit set/cleared in `SYSTEM_PERIP_RST_EN0_REG`. |
| Low | `heap.blood`: `align` validated but always satisfied. | Documented in code and interface: all payloads are 16-byte aligned. |
| Low | `platform.blood`: `Cpu` shareability unstated. | Documented `Cpu` as per-context and not `shareable`; ISR/cross-core paths use target primitives/pinned state. |

## Round 2 verdict: APPROVE

All round-1 findings verified resolved. Remaining medium and low notes applied
in the same pass:

| Severity | Finding | Resolution |
|---|---|---|
| Medium | `heap.blood` `alloc` free-list walk had no iteration bound; a corrupt cycle could loop forever. | Bounded by `size / HEAP_MIN_BLOCK_BYTES`; test builds a two-node cycle and expects `.None`. |
| Low | `Heap.stats` partial totals on corrupt chain undocumented. | Documented stats only meaningful after `Heap.check` true. |
| Low | `panic_oom` duplicates panic line format. | Accepted; streaming avoids heap allocation on the OOM path. |
| Nit | Test indentation at `runtime_tests.blood:312`. | Fixed. |

## Finish gate at approval

- `blood check runtime` -> ok: check
- `blood lint runtime` -> ok: 0 lint findings (before unrelated in-progress workspace packages were added; runtime itself clean)
- `blood test runtime` -> ok: 12 passed, 0 failed
