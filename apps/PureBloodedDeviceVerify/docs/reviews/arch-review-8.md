# Architecture review 8: FLAC sweep playback via first-party pkg/flac

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: decode/error
list duplicated in boot check and run_tone (small, left); each decode copies
the 24 KB FLAC array and produces 102 KB PCM (hardware run had no panic; heap
headroom unmeasured); license CC0 confirmed in repo asset license. Reviewer
did not read assets/package.lock/pkg/flac source; gates cover API.

Changes:
- Removed assets/frequency-sweep.mp3; added CC0 assets/frequency-sweep.flac
  (24,024 B, 32 kHz mono s16, 100 Hz..12 kHz, 0.2 s/step; 16 kHz Nyquist of
  32 kHz I2S documented as not present).
- Added first-party Dep flac source .Blood; package.lock refreshed 11 deps.
- Added generated sweep_audio.blood: SWEEP_FLAC const bytes, sweep_flac() ->
  Vec<u8>, host test decoding to 32 kHz mono s16/102400 PCM bytes.
- main.blood: run_tone decodes FLAC and streams LE s16 mono PCM as stereo
  chunks; boot self-test decodes silently and prints flac_sweep=1/0; restore
  path unchanged. verify.blood removed unused synthesized sweep helpers.

Evidence:
- `blood-dev-new test --frozen`: 9/9 passed; check ok; lint 0 findings.
- riscv32imac build ok; flashed C6 verification image; boot serial shows
  silent=1 and flac_sweep=1, mic/touch self-tests ok, no panic/WDT.
