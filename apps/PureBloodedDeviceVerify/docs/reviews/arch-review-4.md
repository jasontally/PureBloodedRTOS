# Architecture review 4: two-column Wi-Fi, full-width BLE, cooldown, quieter tone

Fresh Haiku 5.5 reviewers (`opencode-go/claude-haiku-5-5#low`):
- `verify.blood` 40-235, 280-380, 540-770; `render.blood` 305-395;
  `main.blood` 65-100, 245-274: APPROVE WITH NOTES.
- Delta `verify.blood` 170-200, 580-600, 607-632, 740-750; `main.blood` 65-95;
  `README.md` 1-40: APPROVE WITH NOTES.

Changes:
- Wi-Fi: large 2-column grid (PREV/NEXT, ADD/DEL, FIELD/SCAN), full-width
  CONNECT and BACK; picker glyph moved to header; on 368x448 buttons are
  161x47 px; on 360x360 ctl_gap shrinks to 7 so buttons are 33 px high and fit
  inside ctl_bottom.
- BLE: full-width stacked ADV/PAIR (80 px high on 448, 70 px on 360) + BACK.
- Registration: REG_COOLDOWN_FRAMES=50 (~250 ms at 5 ms loop) after each
  RegTap; Tick decrements, Down ignores new RegTap during cooldown; main calls
  Tick every loop.
- Tone: 32 chunks (~0.51 s), volume 50, original 6000 table amplitude; root
  cause of silent tone after boot MIC (C6 I2S stop_rx clearing shared RX clock)
  fixed in C6 review 9.
- Pins bumped to BSP 82dc39e / C6 ca43169 / Platform 36d52e5; package.lock
  regenerated (9 verified dependencies).

Findings disposition:
- Medium resolved: 360 Wi-Fi grid no longer falls back to 28 px; ctl_gap
  shrinks so 33 px rows fit within ctl_bottom.
- Low accepted: panels near 200 px minimum may fall back to min_ctl_h=24 past
  ctl_bottom; supported panels are 368x448 and 360x360, both covered by tests.
- Low accepted: BLE 360 height is 70 px (not 74); README does not claim size.
- Hardware evidence: raw CST820 log showed correct tile coordinates and
  release reports caused ghost taps; lift_only fix in C6 review 8 / BSP
  review 9 removes ghost taps. Two MIC captures followed by speaker tone
  captured on Mac microphone: RMS -14.9 dB, peak 0 dB, 800/1600 Hz energy
  171.5/375.9. Updated clean image flashed; `DEVICE VERIFY` screen=368x448.

Checks with fork `blood-dev`: test 8/8 passed, check ok, lint 0.
