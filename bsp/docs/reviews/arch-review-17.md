# Architecture review 17: C6 48 kHz audio for full-range sweep

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. Change (board lib.blood, es8311 lib.blood, es8311 docs): APPROVE WITH NOTES.
   MEDIUM doc finding: es8311 docs/interface.md still said reference 32 kHz setup
   while C6 board moved to 48 kHz. Fixed doc to state MCLK 256x fs; S3 reference
   32 kHz, C6 48 kHz for 100 Hz..16 kHz sweep.
2. Delta re-review: APPROVE WITH NOTES. No blocker/high/medium findings. Doc,
   component comment, and board constants agree; 48 kHz * 256 = 12.288 MHz and
   16 kHz < 24 kHz Nyquist. S3 32 kHz confirmed in board source (out of scope).

Changes:
- `boards/waveshare_esp32c6_touch_amoled_1_8/lib.blood`:
  AUDIO_SAMPLE_RATE_HZ = 48_000.
- `components/es8311/lib.blood` + docs/interface.md: MCLK 256x fs doc; C6
  runs 48 kHz, S3 remains 32 kHz.

Evidence:
- `blood-dev-new test --frozen`: 15/15 passed; check ok; lint 0 findings.
- Hardware 48 kHz FLAC decode/playback verified in DeviceVerify review 15.
