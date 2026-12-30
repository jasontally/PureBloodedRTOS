# Architecture review 8: ES7210 microphones and sound-reactive ripples (v13)

- Date: 2026-12-24
- Scope:
  - `main/bsp/bsp_audio.c`: I2S1 full-duplex RX,
    32-bit slots with 16-bit data, ES7210 init call, mic read/publish shims.
  - `main/main.c`: `g_vis_state` moved to PSRAM heap,
    audio task calls `blood_mic_block`, diagnostic log fields (incl. stack high-water).
  - `blood/platform.blood`: ES7210 init and mic-block
    peak computation, Bsp services, `P_MIC_LEVEL=687`, `app_info` 23.
  - `blood/demo.blood`: `mic_floor_step`,
    `mic_triggers` + test, volume-0-gated sound-reactive ripples in `update_scene`,
    `draw_mic_meter` VU meter.
  - `blood/package.blood`: FFI symbols for audio/mic shims.
  - `tools/build_blood.sh`: export list adds mic functions.
- Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`)
- Verdict: **ship, with medium items checked on hardware**. No blocker or high findings.
- Validation supplied:
  - `blood check .` ok; `blood lint .` 0 findings; `blood test .` 11/11 pass.
  - Device: ES7210 init rc=0 after chip-ID check, ~67-70 fps, audio CPU ~46.6%,
    audio task stack high-water ~4252 bytes free, no panics.
  - Quiet room mic peak ~90-150; Mac speaker tone ~14k-18k; self playback at 45%
    ~12k-20k (gated off by volume==0 rule). Muted test build produced visual ripples
    and HUD VU meter during the tone (camera capture).

## Findings and resolution

- Medium 1 (`blood/platform.blood`, ES7210 identity check): **Fixed.** `mic_init`
  now reads chip ID registers 0x3D/0x3E and requires `0x72/0x10` (datasheet defaults),
  returns -2 on mismatch, and separately verifies reg 0x00 reads back `0x41` (-3).
  Device init returns rc=0 with the new check.
- Medium 2 (32-bit slots vs ES8311 16-bit word length): **Verified.** ES8311 SDP
  regs 0x09/0x0A remain `0x0C` (16-bit; per Waveshare driver `3 << 2`). ESP-IDF
  `i2s_ll_tx_set_sample_bit` sets `tx_bits_mod=15` (16 data bits) and
  `tx_tdm_chan_bits=31` (32-bit slot), MSB-first at first BCLK, so the codec latches
  the first 16 bits of each slot and the trailing 16 bits are zero padding. Device
  speaker recording via Mac mic shows normal Crimson Synth harmonic content
  (dominant 294/311/440/467/587/622/660 Hz), not pitch-shifted or noisy audio.
  Comment added in `platform.blood`.
- Medium 3 (`main/main.c`, mic read after blocking write): **Accepted / measured.**
  `i2s_channel_write` blocks ~8.5 ms of the 16 ms audio period; RX DMA accumulates
  simultaneously and `blood_mic_block` drains it right after, adding <= one period
  of Mic-to-ripple latency (~16-32 ms at 70 fps), well below visual response time.
  No crash or stale-buffer issue; pushed-only mic path does not affect TX timing
  (period stays ~5.108 s per 163840 frames, cpu ~46%).
- Low 4 (`demo.blood`, floor stall on small rises): **Fixed.** `mic_floor_step` now
  adds at least 1 per frame when `raw > floor` (up to `d >> 6` for large gaps) and
  returns `floor` when equal; test updated with 64-threshold cases.
- Low 5 (`demo.blood`, VU meter near round edge): **Fixed.** Meter moved inward
  4 px (x=232..243, y<=341), ~6.5 px inside the 180 px circle radius.
- Low 6 (`main/main.c`, task stack headroom): **Fixed.** Audio report now logs
  `uxTaskGetStackHighWaterMark`; measured ~4252 bytes free on the 8 KiB stack.
- Low 7 (`bsp_audio.c`, volatile mic level): Accepted as is (single 32-bit aligned
  writer/reader; no atomic primitive needed).

## Required before merge

- Record verdict and severities in `docs/reviews/arch-review-8.md`: done (this file).
- Run chip-ID check (medium 1) and confirm ES8311 word length (medium 2) on hardware:
  done as described above.
