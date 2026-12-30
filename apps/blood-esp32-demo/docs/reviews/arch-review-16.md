# Architecture review 16 — runtime.Memory migration, async display DMA, dirty tiles

Date: 2026-12-28
Reviewer: `opencode-go/claude-haiku-5-5#low` (two fresh sessions, each given
`/Users/jtally/.blood/default/share/skill/SKILL.md` lines 1-219).

## Chunk A: firmware memory/IRQ chunk — APPROVE WITH NOTES

Files/ranges read:
- `blood/firmware.blood`: `git diff HEAD` all hunks; contextual lines 9,
  218-223, 514-517, 561-566
- `blood/memory.blood`: diff hunks and lines 17-23, 59-73, 85-101
- `blood/package.blood`: diff (no `ffi`, updated pins)
- `../PureBloodedPlatform/runtime/memory.blood`: 14-22

Findings and resolution:
- Low `firmware.blood` ~207-209: I2S comment was above `display_dma_isr`.
  Fixed: moved back above `audio_dma_isr`.
- Info/Low style on long one-line `with_root` closures: kept as matching
  surrounding style.
- Verified by reviewer: six-region `MemoryMap` covers framebuffer and all five
  heap allocations; no `ffi`, `std.Unsafe`, or `ForeignBuf`; IRQ 18 vs 19 do not
  clash; 3840-word stack comment is accurate.
- ISR safety of `std.port.with_root` (marked unverified by reviewer): checked
  in `std/port.blood:108-115`; it is a direct pinned-root borrow with no lock.
  The SPI2 ISR touches only `dma`/`dma_failed`; the task masks IRQ 18 around
  those reads/writes. `audio_dma_isr` only reads `audio_task`.

Validation supplied: test picked=16 executed=1 passed=16 failed=0 refused=0
(15 cached), check ok, lint 0 findings, esp32s3 build ok.

## Chunk B: async display + dirty tiles — APPROVE WITH NOTES

Files/ranges read:
- `blood/bsp_hw.blood`: diff, lines 1-25, 104-160
- `blood/demo.blood`: 673-678, 2703-2795, 3378-3402, 3516-3571, 3598-3630
- `blood/firmware.blood`: 561-562 (grep)
- `docs/performance.md`: full diff

First verdict was CHANGES REQUESTED with a High finding that `bg` rows 110..179
were unsaved. On re-review the reviewer withdrew it: `save_bg_rows(first_row,
rows)` takes a row count, so `(70, 110)` copies rows 70..179 and part 1 copies
180..203.

Findings and resolution:
- High withdrawn (not a defect).
- Low `DISPLAY_DMA_IRQ` visibility: changed to `priv const`; check passes with
  `firmware.blood:561` in the same package.
- Low constant style: `DISPLAY_DMA_TIMEOUT_CYCLES` also marked `priv const`.
- Low game-mode accumulation: documented in `frame_impl`; marks are cleared by
  the next rebuild when returning to ambient mode.

Final re-review verdict: APPROVE WITH NOTES; no remaining High/Medium findings.
Hardware frame hashes were re-measured for the async pipeline over 15 s:
f=60/120/180/240/300 = 18217/58251/12469/57354/8713, and FPS 45.9 -> 42.1 over
the run; frame total 21.5-24.0 ms.
