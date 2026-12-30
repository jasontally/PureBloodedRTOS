# Arch review 2 - app/driver port to Blood

Reviewer: Claude Haiku 5.5 (review gate), scope: app port changes in
`blood-esp32-demo` after moving drivers and the frame loop into Blood.

## Verdict

Changes requested (no blockers). Findings addressed before shipping:

| Severity | Finding | Resolution |
| --- | --- | --- |
| high | Unsynchronized shared audio state between `audio_task` and `blood_sync_audio` (`main/main.c:35,78`). | `main.c` now publishes the 7 UI inputs into `g_ui_state` under `s_ui_lock`; the audio task snapshots them into `g_audio_state[0..6]` under the same mutex before `blood_crimson_fill`. Only the audio task writes the DSP state during synthesis. |
| high | `bsp_display_wait` gave the semaphore back on timeout, allowing render over an active DMA window (`main/bsp/bsp_display.c:127`). | Wait now blocks with `portMAX_DELAY` and never re-gives the semaphore; render/submit order guarantees DMA completion before the rows are reused. |
| medium | `bsp_panel_tx_param` ignored `cap` and forwarded `n` unchecked (`main/bsp/bsp_display.c`). | Shim rejects `n > cap` before calling `esp_lcd_panel_io_tx_param`. Blood callers pass the 16-byte stack buffer with `len <= 16`. |
| low | Failed display init leaks SPI/panel handles (`bsp_display.c`). | Boot failure is terminal (`app_main` returns); accepted for one-shot init. |
| low | `BUILD_EPOCH` / `BUILD_TZ` captured at CMake configure time (`main/CMakeLists.txt`). | Documented in `main/CMakeLists.txt`: run `idf.py reconfigure` to refresh. |
| low | ES8311 ID reads and codec init return code were not checked (`bsp_audio.c`). | Codec init rc and ID reads now checked; init returns an error on mismatch. |
| low | Audio task has no explicit yield. | Confirmed `bsp_audio_write` (`i2s_channel_write` with 1 s timeout) blocks for the remaining ~10 ms of each 16 ms period; audio task yields to core 1 idle. |

## Verification after fixes

- Device serial: 78.8-82.3 fps, render ~10.7 ms, wait ~35 us, submit ~330 us,
  touch ~625 us, audio cpu 36.4%, zero panics.
- Frame hashes unchanged at frames 60/120/180/240/300/360:
  `00000040`, `0000c7a8`, `000063c1`, `0000c358`, `0000c140`, `000004b0`.
- `blood check .` ok, `blood lint .` 0 findings, `blood test .` 4/4 pass
  (dev compiler and installed compiler).
- Native preview builds and runs (`tools/preview.c`).

## Not verified by reviewer

Reviewer did not confirm runtime performance/hashes; those were verified by
serial logs and the on-device run above. Reviewer did not read full bodies of
`platform.blood`, `frame_impl`, `sync_audio`, `bsp_board.c` or later
`build_blood.sh` lines; local tests and device run cover those paths.
