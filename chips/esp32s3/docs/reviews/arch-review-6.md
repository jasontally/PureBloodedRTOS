# Architecture review 6 — 64 KiB DCache / 64-byte line configuration

Reviewer: `opencode-go/claude-haiku-5-5#low` (independent review subagent).
Scope:
- `psram.blood` lines 520-665
- `live_tests.blood` lines 415-445
- `docs/interface.md` lines 246-258

## Verdict: APPROVE WITH NOTES (no blocker/high/medium findings)

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| Low | `psram.blood` cache comment | Comment said high bank is in bits 7:6 while helper masks/writes bits 7:4. | Reworded to state low bank in bits 5:4 and high bank in bits 7:6 (`0x10 | 0x80 = 0x90`). |
| Low | `psram.blood` helper literal | `0x90`/`~0xF0` unnamed. | Left inline with the comment naming the two encoded banks; no functional change. |

## What was verified

- Disassembly of the ESP32-S3 ROM `Cache_Occupy_DCache_MEMORY` and
  `Cache_Set_DCache_Mode` thunks confirmed the encodings:
  - `dcache_ctrl_64k`: clear bits 4:3 and 2, set bit 2 (size FULL 64 KiB)
    and bits 4:3 = 2 (64-byte line).
  - `dcache_dataarray_64k`: `(flat & ~0xF0) | 0x90` for
    `(DBANK0=1, DBANK1=2)`.
  - `dcache_usage_64k`: clear bits 3:2.
- Tests cover the three helpers; read-modify-write preserves unrelated bits
  and the bank bit fields do not overlap.
- `docs/interface.md` matches the code: 64 KiB DCache, 64-byte line, CS1
  enabled.

## Hardware verification

Waveshare ESP32-S3-Touch-LCD-1.85C: firmware boots with the 64 KiB/64-byte
line DCache configuration, renders the World Flip title and level 1, and
reports title ~59.2 fps and play order 1 ~41.3 fps.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedESP32S3` with target compiler and
`BLOOD_STD_STORE=/tmp/stdstore-pureblooded`:

- `check .` -> `ok: check`
- `test live_tests.blood` -> `ok listed=0 picked=19 executed=13 passed=19 failed=0 skipped=0 refused=0 cached=6`
- `lint .` -> `ok: 0 lint findings`
