# Architecture review 7: on-device frequency-sweep verification tone

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
First pass APPROVE WITH NOTES; reviewer noted sweep tests and restore path
were outside supplied ranges. Follow-up read of verify.blood 825-840 and
main.blood 95-105 returned APPROVE with no findings.

Changes:
- `verify.blood`: replaced fixed 800 Hz test with 100 Hz..12 kHz sweep matching
  assets/frequency-sweep.mp3 steps (16 kHz Nyquist documented as not
  reproducible on 32 kHz I2S); added SWEEP_STEPS/CHUNKS_PER_STEP/PERIOD_Q16,
  sweep_frequency, sweep_step_q16, sweep_sample_at, sweep_advance phase helpers
  and unit assertions.
- `main.blood`: run_tone loops 8 sweep steps x 8 chunks of 510 stereo frames
  with phase accumulator; unchanged restore path (amp off, volume 0, mute on)
  always runs; remains silent by default and only plays on explicit TONE tap.

Evidence:
- `blood-dev-new test --frozen`: 8/8 passed; check ok; lint 0 findings.
- riscv32imac build ok; flashed C6 verification image; boot self-tests pass
  (screen=368x448, mic ok=1, touch sim ok=1, silent=1), no panic/WDT.
