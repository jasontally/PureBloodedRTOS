# Architecture review 2 — cold octal PSRAM init + MMU/cache mapping

Reviewer: `opencode-go/claude-haiku-5-5#low` (session `ses_d4ebcd964ffewonc6wFLhN5ny6`)
Commit reviewed: `0d73e79` (diff vs `04b9528`, with `psram.blood`, `probes.blood`, `flash.blood`, linker/docs context).

Verdict: **no blocker or high findings**.

Hardware evidence supplied: `esp32s3.psram_probe_main` at `0x0` printed
`psram_init PASS`, `psram_pages PASS` (128 distinct pages), `psram_probe PASS`,
`PROBE PSRAM PASS`. Host gate at review time: `blood check` ok, `blood test`
16/16 passed, `blood lint` 0 findings.

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| Medium | `psram.blood:444,453` | `psram_set_din_config` also wrote SPI1 SMEM DIN registers without justification. | Removed the SPI1 writes; only SPI0 SMEM DIN/NUM are written, with a comment citing ESP-IDF `mspi_timing_ll_set_psram_din_mode`. Values are fixed `(0,0)`, so hardware register state is unchanged. |
| Medium | `psram.blood:599` | Discarded DCache sync timeout allowed silently continuing with cache enable. | `reg_wait_mask` result is checked; timeout returns stage `10` before enabling DCache. |
| Medium | `docs/interface.md`, `psram.blood:499,604` | “validated across all 128 pages” overclaimed timing margin from a single boot. | Reworded to a one-word-per-page functional probe on one board, explicitly not a timing-margin qualification. |
| Low | `psram.blood:582-603` | Raw register offset literals and unclear DCache reset sequence. | Added named register/bit constants for `SYSTEM_CACHE_CONTROL`, `EXTMEM_CACHE_WRAP_AROUND_CTRL`, `SENSITIVE_*`, `S0_MISC`, `S0_CACHE_FCTRL`; documented clock-on/reset-assert/reset-release sequence. |
| Low | `live_tests.blood:375` | Test name still implied old stub contract. | Renamed to “psram cold init fails closed when no PSRAM device responds”. |
| Low | `psram.blood:79-83`, `docs/interface.md` | Warm-call mapping behavior docs could differ. | Clarified cold start vs existing-mapping reuse in `docs/interface.md` and kept `psram_init_and_map` doc aligned. |

All fixes are non-blocking cleanups; host gate re-run after fixes: check ok, test
16/16 passed, lint 0 findings.
