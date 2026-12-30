# Architecture review 4 — PSRAM init in IRAM and ICache linker reservation

Reviewer: `opencode-go/claude-haiku-5-5#low` (review gate).
Scope (commit `a72f1d9` diff vs `f5e8712`):
- `psram.blood` (all top-level PSRAM functions `@section(".iram1.text")`, module header explains flash-XIP cache/MSPI safety)
- `linker/internal_ram.ld` (IRAM origin `0x40378000`, length `0x68000`; DRAM dummy from IRAM origin)
- `linker/app.ld` (app IRAM `0x403A5000` length `0x14000`, DRAM `0x3FCB5000` length `0x34000`; ICache window documented)
- `docs/interface.md` (ICache-reserved low 32 KiB, linker layout, PSRAM IRAM requirement)

Gate at review: `blood check .` ok, `blood lint .` 0 findings, `blood test` 19/19 passed; World Flip XIP build linked and booted on hardware.

## Verdict (round 1)

**Approve with notes.** No blocker or high findings.

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| Medium | `docs/interface.md:215` | Doc said `internal_ram.ld` IRAM length `0x67000`, script is `0x68000`. | Corrected doc to `0x68000`. |
| Low | `psram.blood` module header | IRAM placement rationale appeared only on `psram_octal_init`, not module header. | Moved explanation into the module header and removed duplicate paragraph. |

Reviewer verified `.iram1.text` ordering in both linkers, app/bootloader disjoint map, and internal RAM dummy advancement. No open findings.
