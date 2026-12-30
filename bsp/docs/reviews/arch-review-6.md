# Architecture review 6: C6 board audio and ES8311 controls

Reviewers: fresh Haiku 5.5 sessions (opencode-go/claude-haiku-5-5#low):
- `components/es8311/lib.blood`, `components/es8311/docs/interface.md`:
  APPROVE WITH NOTES.
- `boards/waveshare_esp32c6_touch_amoled_1_8/audio.blood`, `board.blood`,
  `AGENTS.md`: APPROVE WITH NOTES.
- `boards/waveshare_esp32c6_touch_amoled_1_8/lib.blood`, `package.blood`,
  `package.lock`: APPROVE WITH NOTES.
- Post-review `i2s.blood` RX_EOF_NUM fix + `audio.blood` cleanup: fresh session,
  APPROVE WITH NOTES (no blocker/high/medium).

Files read:
- `es8311/lib.blood` 1-104, `es8311/docs/interface.md` 1-25, vendor
  `es8311.c` 296-430.
- `audio.blood` 1-88, `board.blood` 1-13, `AGENTS.md` 1.
- `lib.blood` 1-155, `package.blood` 1-14, root `package.lock` 1-47.
- Vendor `es8311.h` mic gain enum confirmed 0..7 (0 dB..42 dB).

Findings resolved / disposition:
- Low `audio.blood`: sample cap doc corrected to 2046 samples / 1023 frames.
- Low `audio.blood`: `audio_capture` rejects `nbytes > base.bytes`.
- Low `audio.blood`: `runtime.Time` stays on `Audio` layer because
  `es8311.init` requires it (blood check confirmed; reviewer removal suggestion
  was not valid).
- Low `audio.blood`: start_rx failure path now calls `stop_rx` and uses named
  error matches; lint 0.
- Medium `package.lock` (es8311 missing): not applicable. `es8311` is a local
  workspace member; root `package.lock` lists external Git deps only.
  `blood pkg lock` reports 5 verified dependencies.
- Note `I2S_MAX_DMA_BYTES`: confirmed 4092 in `drivers/i2s.blood`.

Checks in `PureBloodedBSP`:
- `blood-dev test`: 15/15 passed (7 executed, 8 cached), refused=0.
- `blood-dev check`: ok; `blood-dev lint`: 0 findings.

Hardware evidence (ESP32-C6): `board init ok`, `tx_chunks=8 tx_ok=1`,
`vol_ok=1 amp_ok=1`, `cap1=1 cap2=1 peak=141 nonzero=1018 sumsq=1648785
diff=1015`; default volume 0 and amplifier off.
