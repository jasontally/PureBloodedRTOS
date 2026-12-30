# Architecture review 3: larger Wi-Fi/BLE controls, two-row batching, tone test

Fresh Haiku 5.5 reviewers (`opencode-go/claude-haiku-5-5#low`):
- `main.blood` 1-273, `README.md` 1-36: APPROVE WITH NOTES.
- `verify.blood` 40-215, 550-717, `render.blood` 285-380:
  APPROVE WITH NOTES.

Changes:
- Wi-Fi grid: 3 buttons per row on rows 1-2, full-width CONNECT on row 3,
  full-width BACK; BLE ADV/PAIR on row 3; adaptive button height (45 px on
  368x448, ~26 px min on 360x360); larger BACK (short/8).
- CO5300 two-row minimum window: draw_screen batches two rows; odd heights
  rejected.
- Tone test: ~0.64 s (40 chunks) at volume 80 with 150 ms NS4150B startup
  wait; restores amplifier off, volume 0, mute.

Findings disposition:
- Medium process `README.md`/`main.blood`: new tone path needed hardware log.
  Recorded: exact run_tone parameters captured by Mac microphone while device
  played: mean_volume -17.1 dB, max_volume 0.0 dB (audible output).
- Medium note `verify.blood` 176-179: on 360x360 fallback button height leaves
  10 px gap to BACK instead of 15 px; no overlap, accepted for small panel.
- Low `main.blood`: repeated BoardError catch list accepted as pre-existing.
- Low `verify.blood`: summary claimed 48 px; computed height is 45 px on
  368x448 (test asserts >=44 px). Corrected in this record.
- Low `main.blood`: odd-row comment is accurate because odd heights are
  rejected before draw.

Checks with fork `blood-dev`: test 7/7 passed, check ok, lint 0.
Hardware: updated UI rendered on ESP32-C6; microphone self-test ok, touch shim
ok, default silent. Tone test hardware capture above.
