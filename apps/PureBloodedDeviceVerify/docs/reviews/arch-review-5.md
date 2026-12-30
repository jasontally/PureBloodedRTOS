# Architecture review 5: MOTION verification tile and frequency-sweep asset

Fresh Haiku 5.5 reviewers (`opencode-go/claude-haiku-5-5#low`):
- Initial pass on `verify.blood` 20-235/300-380/595-674, `render.blood`
  90-125/385-468, `main.blood` 1-180/240-310, README, asset license:
  APPROVE WITH NOTES (two medium fixes requested).
- Focused delta on `verify.blood` 525-577/730-791, `main.blood` 95-135/225-250,
  `render.blood` 400-435, README 1-45: APPROVE WITH NOTES.

Changes:
- Added generic `bsp.Motion` consumer: MOTION menu tile opens live screen;
  `update_motion` reads accelerometer mg + gyro dps every 20 ticks, logs samples,
  and shows ACC 1G OK when |a| is 0.5g..1.5g.
- Added pure `motion_magnitude_ok` in verify.blood with boundary tests
  499/500/1500/1501 mg and (600,800,0).
- Added distinct `motion_error` state: read/init failures log and render
  "NO IMU / READ FAIL" instead of looking like tilt.
- Menu now 4 rows (3 two-column rows + full-width MOTION) with layout bounds
  tests on 368x448 and 360x360.
- Added `assets/frequency-sweep.mp3` (CC0-1.0 generated 100 Hz..16 kHz stepped
  tones, 9 s mono 48 kHz 128 kbps) + license note; README updated to seven
  tiles and assets.
- Pins bumped to BSP 0588013 / C6 1fcb08d / Platform 36d52e5; package.lock
  regenerated (9 verified dependencies).

Findings disposition:
- Medium resolved: NO IMU/READ FAIL state and one-time failure log added.
- Medium resolved: motion magnitude helper pure and boundary-tested.
- Low `render.blood:429` "ACC 1G OK" is a 0.5-1.5g range check label; accepted
  as understandable wording.
- Low init-failure then read-failure log suppression: state still shown on
  screen; accepted.
- Low `render.blood` i32::MIN subtraction traps only for unreachable unbounded
  values; sensor range bounded; accepted.

Checks with fork `blood-dev`: test 8/8 passed, check ok, lint 0.
Hardware: QMI8658 who=5 init=1, 40 samples read (ax~625 ay~-178 az~-4040 raw
~1g), target build succeeds.
