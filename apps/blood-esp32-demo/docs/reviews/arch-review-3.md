# Architecture review 3: Crimson Synth v5 water synthesis

- Date: 2026-12-24
- Scope: `blood/demo.blood` audio section (Crimson Synth water layers)
- Reviewer: Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`), two rounds
- Validation supplied to reviewer:
  - `blood check .`: `ok: check`
  - `blood lint .`: `ok: 0 lint findings`
  - `blood test .`: `ok listed=0 picked=5 executed=2 passed=5 failed=0 skipped=0 refused=0 cached=3`
  - Device log: `audio frames=491520 bufs=320 synth=7453us i2s=8508us period=5115000us cpu=46.6%`; ~77 fps; no panics.
  - Offline 24 s bands (before -> after): 600-2k -27.7 -> -24.1 dB; >2k -34.1 -> -26.1 dB; RMS -13.7 -> -13.3 dB; peak -2.4 -> -1.3 dB.

## First round: fix required

- **High** `demo.blood:2365-2376`, `2345-2346`: micro-bubble voices decayed only while the
  envelope was > 0.0005, leaving it in (0.0004995, 0.0005]; the free check required
  <= 0.0002, so both voices locked and no further micro-bubbles played after the first pair.
  Fix applied: set the envelope to exactly 0.0 on crossing <= 0.0005, and added the
  regression test "crimson micro-bubbles keep triggering and release their voices"
  (`demo.blood:2631-2646`, 160 buffers, asserts active_ticks/free_ticks > 10).
- **Low** pitch comment/constant mismatch: corrected comment (final wording is
  "Minnaert bubble resonance around 730-1190 Hz").
- **Low** drip chirp rise (~10x capped at 4.5 kHz): matches the intended upward-chirp model;
  verified in the drip-only spectrogram (`shots/ichor_v5_drip_only_spec.png`).
- **Low** CPU margin: 45.7% core 1 initially; 46.6% after the fix; acceptable, keep watching.
- Checked and fine: state slots 101-112 are free (no overlap with A_MOAN_PH2=100 or
  A_RV_BASE=128); all new state is loaded/stored in matching order; integer ranges stay below
  2^31; frequency caps below Nyquist; zero-crossing start phases; SVF coefficients stable;
  soft-clip headroom fine.

## Second round: ship

- High finding resolved: envelope reset to 0.0 makes voices pass the <= 0.0002 free test;
  new test would have failed on the old code.
- Remaining low findings: comment wording (fixed to neutral wording), test is a coarse
  smoke test at buffer boundaries (acceptable), CPU margin ~53% headroom (watch when adding
  voices).
- **Verdict: ship.**
