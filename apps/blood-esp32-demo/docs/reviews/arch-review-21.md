# Architecture review 21 — adaptive performance, real-time game pacing, hidden-game hint

Reviewers: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), chunks for `core/demo.blood`, `core/adaptive.blood`, and the C6/S3 entry changes (the C6 entry chunk is also recorded in `apps/PureBloodedAdaptiveDemo/docs/reviews/arch-review-12.md`).

## Verdict: APPROVE WITH NOTES (after fix)

- `core/demo.blood` (diff lines 1-428): APPROVE WITH NOTES. Verified `P_DT_Q8` (699) does not collide with game/mote/detail fields; hint pill words 18..161 on rows 278..305; 2x HUD glyph path indexes the 2520-entry HUD_MASKS in bounds; jump buffer, idle timer and crash pause convert consistently to Q8 ticks; dt clamp keeps the maximum step under the narrowest collision window. LOW: water comment said "halving" after changing to quarter resolution — fixed.
- `core/adaptive.blood` (diff lines 1-77): CHANGES REQUESTED, high: `fill_display_words_native` did not clear side-border words on content rows, so a reused DMA row buffer could keep stale border pixels. Fixed by writing every output word (core word or 0) and adding a stale-buffer test. Re-review (diff lines 1-84): APPROVE WITH NOTES, high finding resolved. LOW: `out.len()` is already u64 in Blood; kept as is.
- C6 `main.blood` + S3 `platform.blood` (diff lines 1-149): APPROVE WITH NOTES. Verified `P_APP_LAST_US = APP_BASE + 21` in range; C6 dt conversion from ns (16,666,667 ns per tick) matches S3's 15360 Q8/s with the same 64..2048 clamp; P_APP_LAST_US initialized in app_init. LOW: C6 title-band offset hard-coded 70 — replaced with `blooddemocore.TITLE_BAND_ROWS`; LOW: local named `mut_dt` renamed `dt_ns`; LOW: `src_cols` remains allocated on the native path — accepted (tiny, keeps the scaled fallback simple).

No open blocker/high/medium findings after fixes.

## What changed

- `P_DT_Q8` (elapsed frame time in Q8 1/60 s ticks) is written by both entries; game speed/distance, jump physics, spawn countdowns, obstacle/mote motion, jump buffer, crash pause and idle timeout advance by it. Base speed 400, cap 680, ramp /25 (was 330/530/40), obstacle spacing 130..194 px (was 100..164).
- Ambient hint `HIDDEN GAME: HOLD TO PLAY`: opaque dark pill + 2x-scaled integer HUD glyphs drawn only in mode 0 when the volume overlay is hidden.
- Low detail (C6): half-horizontal sky rows, quarter-vertical water strips, `fit_native_for` 1:1 360x360 canvas (4 px side margins), `fill_display_words_native` row copy into the DMA batch buffer via a `runtime.Memory`/OwnedMemory slice, static title band and black margins sent only on first frame/mode change. High detail (S3) rendering unchanged apart from the hint and game pacing.

## Gate and hardware evidence

- Host (rv64 compiler + matching stdstore): check ok, lint 0 findings, 19/19 tests in demo/adaptive/quality; the full workspace check for the touched apps passes.
- C6 hardware: ambient frame time ~70-78 ms (from ~113-117 ms, about 13-15 fps vs 8.5); in-game ~75-95 ms. Long-press enters Ichor Skimmer; HUD score/obstacles/motes advance in real time; hint pill visible in ambient and gone in game.
- S3 hardware: ~33-40 fps, hint pill visible; long-press enters Ichor Skimmer; score advanced 57 -> 110 -> 155 in ~7 s of injected jumps (obstacles arrive ~3 s after game start on both boards).
