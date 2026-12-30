# Architecture review 6: BOOT-button volume and overlay (v11)

- Date: 2026-12-24
- Scope:
  - `blood/platform.blood`: GPIO0/BOOT MMIO input,
    debounce/hold/repeat state machine, ES8311 DACREG32 volume mapping and writes,
    state words 675-684, app event bit 512, app_info 18/19.
  - `blood/demo.blood`: `draw_volume_overlay`, VOLUME
    label mask, 20-step meter, animated marker line, direction arrow, NN/100 text.
  - `main/main.c`: log `volume=NN` on event bit 512.
- Hardware basis: schematic Key1 = GPIO0 BOOT (10K pull-up, active low);
  Key2 = RESET/CHIP_PU (hardwired reset, not readable). Only BOOT is usable.
- Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`)
- Validation supplied:
  - `blood check .`: `ok: check`
  - `blood lint .`: `ok: 0 lint findings`
  - `blood test .`: 8/8 passed (volume mapping test included)
  - Clean device: 68-71 fps, audio cpu 46.0%, no panics, no spurious volume events.
  - Scripted GPIO0 injection on device logged volume=50 (short tap) then 45/40/35/30...
    (hold down + repeat); overlay visible on camera; clean firmware reflashed.

## Findings and resolution

- **Medium** `platform.blood:708` (discarded codec_write result): fixed. `volume_step`
  now checks `codec_write(0x32, ...)` return code and only updates `P_VOL_LEVEL` on
  success; failed I2C writes leave both the state and overlay level unchanged.
- **Low** `P_VOL_DIR` arrow set on taps/holds that could not change volume (clamp at
  0%/100%): fixed. Direction is updated only when `volume_step` reports a successful
  change; repeat steps update level when possible without forcing a stale arrow.
- **Low** repeat timing in frames: accepted; ~10 frames at 62-70 fps is ~0.14-0.16 s.
- **Low** 0% mutes DAC reg 0x32: intended (0 is mute in ES8311); 100% = 255.
- **Low** NN/100 text vertical fit: verified in native preview and device capture; fits
  inside panel.
- **Style** `mut_changed` renamed to `changed`.
- Reviewer verified GPIO0 MMIO register/bit configuration, active-low polarity, strapping
  behavior after boot, volume mapping 0/45/50/100, state offsets 675-684, event bit 512,
  app_info 18/19, overlay byte order/bounds, and debounce/hold logic.
- Re-validation after fixes: `blood check` ok, `blood lint` 0, `blood test` 8/8 pass;
  clean firmware rebuilt, flashed, runs ~68-71 fps with no panics and no spurious volume
  events.

**Final verdict: ship.**
