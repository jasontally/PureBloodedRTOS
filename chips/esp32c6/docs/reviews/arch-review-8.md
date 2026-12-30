# Architecture review 8: CST820 release-report ghost taps

Fresh Haiku 5.5 reviewer (`opencode-go/claude-haiku-5-5#low`) read:
- `touch.blood` 1-105 (full file)

Verdict: APPROVE WITH NOTES.
- Hardware raw log showed CST820 sends real press reports (points=1,
  event 0/2) and release reports (points=0, event=1) with coordinates.
  Treating release as `lift_only=true` made `TouchTracker` synthesize extra
  Down/Up taps per release (ghost TONE taps and registration duplicates).
- Fixed: `cst820_report_sample` now always sets `lift_only=false`; release
  still transitions the tracker to Up while `pressed=true` reports taps.
  Test updated to assert a release report is neither pressed nor lift-only.
- Note `touch.blood` 46/88: `Sample.lift_only` is now always false for CST820;
  accepted because `bsp.TouchSample`/tracker keep the shared field for other
  controllers (S3 CST816 collapsed-tap path still uses it).

Checks with fork `blood-dev`: test 12/12 passed, check ok, lint 0.
Raw hardware evidence: press events for TONE/WIFI/SCAN mapped to the correct
tiles during capture; release reports caused duplicate actions before fix.
