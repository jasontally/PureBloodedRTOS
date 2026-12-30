# boot architecture review 1

Reviewer: opencode-go/claude-haiku-5-5#low (subagent `ses_d4fc0701bffegpdj03691Dnmhs`)
Scope: new package `boot/` (`flash.blood`, `bytes.blood`, `partition.blood`,
`md5.blood`, `image.blood`, `ota.blood`, `startup.blood`, `boot.blood`,
`boot_tests.blood`, `docs/interface.md`, `package.blood`).

## Round 1 verdict: CHANGES REQUESTED

| Severity | Finding | Resolution |
|---|---|---|
| High | H-1 `image.blood`: `.Load` segments were bounded only by partition size, not by the RAM window; a segment starting in DRAM could run past its end into peripheral/unmapped space or bootloader RAM. | Added the same-window check in `verify_image` for `.Load` segments: both first and last bytes must be in the same `is_internal_ram` or `is_rtc_ram` class, returning `BadLoadAddress`; `load_image` verifies before writing. Added test "image rejects load segment crossing RAM window" asserting rejection and untouched RAM. |
| Medium | M-1 `boot.blood`: with 17+ OTA app entries, `slot == 16` produced subtype `0x20` (`PART_SUBTYPE_APP_TEST`), booting a test partition as the selected OTA slot. | Guarded OTA selection with `slot < 16` before computing subtype `0x10 + slot`. Added test "ota selection does not alias test subtype when ota count exceeds 16". |
| Medium | M-2 `partition.blood`: `verify_partition_table` did not check 4 KiB alignment/zero size, pairwise overlap, or that the table window fits in flash; `PARTITION_TABLE_MAX_LEN` was unused. | Added table-window `OutOfBounds` check using `PARTITION_TABLE_MAX_LEN`, 4 KiB offset/size alignment and non-zero size (`Misaligned`), pairwise overlap check in fixed 96-element arrays (`Overlap`, no heap), and strict end-record type/subtype check (word0 `0xFFFF_FFFF`). Added tests "partition table rejects misaligned, overlapping, and out-of-window tables" and bad end record. |
| Medium | M-3 `image.blood`: heap use of `std.crypto.Sha256` in `verify_image`/`load_image` was assumed but not measured against the interface doc's "no heap allocation" claim. | Added `@budget(max_heap_allocs: 0)` wrappers `verify_hashed_budget` / `load_hashed_budget` and test "verify and load of hashed image allocate zero heap blocks"; both pass under the installed compiler. The test recording layer is pre-populated so its own `Vec` growth does not confound the load check. Interface doc claim is now verified by test. |

Low notes applied in the same pass:
- L-1: removed redundant `checksum_probe_len` local in `verify_image`.
- L-2: fixed `flash.blood` header typo ("The boot package reads").
- L-3: `PARTITION_TABLE_MAX_LEN` now used by the table-window bounds check.
- L-4: `load_image` now checks `v_base >= bus_base` and `index < MMU_ENTRY_COUNT` before `soc.mmu_map`, returning `BadLoadAddress`.
- L-5: added tests for `.Load` overrun, 17-OTA slot subtype guard, misaligned/overlap/table-window rejection, `.Ignore` segment checksum/no-write behavior, and RFC 1321 MD5 known-answer vectors (`""`, `"abc"`, `"message digest"`).
- Confirmed end-record change is present in `partition.blood` (`verify_partition_table`) and tested in `boot_tests.blood`.

## Finish gate after fixes

- `blood check boot/` -> ok: check
- `blood lint boot/` -> ok: 0 lint findings
- `blood test boot/` -> ok: 20 passed, 0 failed

## Round 2 verdict: APPROVE WITH NOTES

See `boot/docs/reviews/arch-review-2.md`. Round 1 findings H-1, M-1, M-2, M-3
and L-1..L-5 were confirmed resolved; Round 2 notes (zero-heap budgets for
partition/boot paths, narrowed load failure doc wording, live-layer no-heap
requirement) were applied.
