# Architecture review 15: full-range 48 kHz FLAC sweep through 16 kHz

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. Sweep change (main.blood tone/boot decode checks, generated sweep_audio.blood
   header/test, README asset bullet, package pins): APPROVE WITH NOTES.
   MEDIUM README finding: duration said 0.2 s each while asset is 0.1 s/step
   (86,400 PCM bytes). Fixed to 0.1 s each.
2. README delta re-review: APPROVE, no findings. Arithmetic 9 * 0.1 s *
   48000 * 2 = 86,400 bytes confirmed.

Changes:
- `assets/frequency-sweep.flac`: CC0 generated mono 48 kHz s16 sweep,
  100/250/500/1k/2k/4k/8k/12k/16k Hz, 0.1 s each, 22,323 bytes.
- `sweep_audio.blood`: regenerated 22,323-byte array + 86,400-byte decode test
  at 48 kHz mono.
- `main.blood`: tone decode and boot flac_sweep check use 48 kHz mono and
  86,400 PCM bytes, decode limit 150,000; comment updated.
- `README.md`: asset license description updated (MP3 removed, FLAC 48 kHz).
- `package.blood`/lock: BSP/board pin 1e6dfa2d7fa1ae978b33d7b9279cc9d2e6a93e9c
  (C6 board 48 kHz audio, BSP review 17); ESP32-C6 pin unchanged b020df34.

Evidence:
- Host gates: test 11/11 passed; check ok; lint 0 findings.
- Hardware: earlier 0.2 s/172,800-byte variant panicked during boot decode
  (Illegal instruction, memory pressure); 0.1 s variant boots cleanly with
  flac_sweep=1, lp_core=1, bt_bb_init=1, no panic.
- UART TONE tap: `tone runs=1 ok=1 silent_restored=1`, tap wall ~3.2 s.
- 60 s gate: bytes=2208 panic=0 port_present=True status_ack=True.
