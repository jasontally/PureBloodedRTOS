# boot architecture review 2

Reviewer: opencode-go/claude-haiku-5-5#low (subagent `ses_d4fc0701bffegpdj03691Dnmhs`)
Scope: re-review of `boot/` after Round 1 fixes (`image.blood`,
`partition.blood`, `boot.blood`, `md5.blood`, `boot_tests.blood`,
`docs/interface.md`).

## Round 2 verdict: APPROVE WITH NOTES

Files and ranges checked (orchestrator re-read):
- `flash.blood:1-12` (Round 1 L-2 typo fix confirmed)
- `image.blood:340-369` (`.Map` guard before MMU write, `.Ignore`, `.Invalid`)
- `image.blood` and `partition.blood`, `boot.blood`, `md5.blood`, `boot_tests.blood`, `docs/interface.md`: full reviewer pass.

No blocker, high, or medium finding remained open. Round 1 H-1, M-1, M-2, M-3,
and L-1..L-5 were confirmed resolved. Notes from Round 2:

| Severity | Finding | Resolution |
|---|---|---|
| Low | L-1: zero-heap `@budget(max_heap_allocs: 0)` wrappers covered only `verify_image`/`load_image`, while the interface doc claimed no heap allocation across production paths. | Added `verify_table_budget` wrapper for `verify_partition_table` and `boot_budget` wrapper for `boot`, with test "partition verification and boot path allocate zero heap blocks"; all three budget tests pass. |
| Low | L-2: `docs/interface.md` said invalid images leave memory untouched; `load_image` can fail on a post-verification map guard after earlier writes (though unreachable for an image that passed `verify_image`). | Narrowed the doc sentence: verification failures leave memory untouched; a post-verification map failure can leave earlier writes/mappings in place. |
| Info | I-1: OTA slot counting still covers more than 16 entries, but `slot < 16` guard skips slot 16 and the test confirms factory fallback. | No change needed; behavior documented in `docs/interface.md`. |
| Info | I-2: Live `soc.Mmio`/`Flash`/`BootTarget` layers must also avoid heap allocation for the zero-heap claim to hold on hardware. | Added explicit no-heap requirement for all three live layers in `docs/interface.md` Integration requirements. |
| Info | Confirm L-2 Round 1 typo fix in `flash.blood:3`. | Confirmed: line reads "The boot package reads partition tables, images, and OTA state through this". |

## Finish gate after notes

- `blood check boot/` -> ok: check
- `blood lint boot/` -> ok: 0 lint findings
- `blood test boot/` -> ok: 21 passed, 0 failed (17 executed, 4 cached)
