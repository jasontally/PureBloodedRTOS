# Architecture review 28 — active docs and SVG platform support cleanup

Reviewers: `opencode-go/claude-haiku-5-5#low` (nine fresh sessions for the
initial chunks, then four fresh re-check chunks and one final platform wording
re-check). Initial commit `f7aa207`, fixes `301489c` and `beaea7b`.

Files/ranges read (from `git show f7aa207`, `git show 301489c`,
`git show beaea7b`, plus surrounding lines):
- Chunk 1: `README.md`, `assets/og.svg`, `assets/stack.svg`.
- Chunk 2: `docs/stack.md`, `docs/releasing.md`, `docs/network-stack-plan.md`.
- Chunk 3: `platform/README.md`, `platform/assets/og.svg`, `bsp/README.md`.
- Chunk 4: `chips/esp32s3/README.md`, `chips/esp32s3/docs/interface.md`,
  `bsp/boards/waveshare_esp32s3_touch_lcd_1_85c/docs/interface.md`.
- Chunk 5: `apps/blood-esp32-demo/README.md`,
  `apps/blood-esp32-demo/ESP32/README.md`,
  `apps/blood-esp32-demo/ESP32/blood-port.md`.
- Chunk 6: `apps/PureBloodedDeviceVerify/README.md`,
  `apps/PureBloodedDeviceVerifyS3/README.md`, `apps/QemuDemoKit/README.md`.
- Chunk 7: `apps/PureBloodedDeviceVerify/assets/logo.svg`,
  `apps/PureBloodedDeviceVerify/assets/og.svg`, `rtos/assets/og.svg`.
- Chunk 8: `rtos/README.md`, `rtos/docs/test-plan.md`,
  `rtos/docs/differences.md`.
- Chunk 9: `rtos/docs/gaps.md`, `rtos/docs/port.md`.
- Cross-checks: `workspace.blood`, package manifests, `docs/stack.md`,
  `docs/qemu-riscv-platforms.md`, `chips/esp32c6/`, `chips/qemu/`,
  `apps/QemuShaktiCBloodDemo/`, platform component directories, remote fork
  branches, and SVG XML parsing.

Initial verdicts:
- APPROVE: DeviceVerify/QEMU docs; asset SVGs.
- APPROVE WITH NOTES: ESP32 demo docs; chip/board docs; RTOS docs parts 1-2;
  stack/release docs; root docs/SVGs.
- CHANGES REQUESTED: platform/BSP docs (high broken links).

Findings and resolution:
- High: `bsp/README.md` linked nonexistent `docs/interface.md` for `es7210`
  and `pcf85063`. Links changed to the existing component directories.
- Medium: `platform/README.md` wording claimed `audio` was shared with QEMU
  builds. Corrected to net shared ESP32/QEMU, audio used by ESP32 DeviceVerify
  apps, radio shared PHY helpers. Re-review **APPROVE**.
- Medium: `docs/stack.md` and root README/stack SVG called S3 board `soc` a
  test-only dependency. Corrected to a regular dependency matching the
  manifest.
- Medium: `assets/stack.svg` machine count said "+ 10 more" for a 12-machine
  list. Corrected to "+ 9 more machines"; S3 board deps and "board pkg" wording
  fixed.
- Low: broken relative paths to `docs/qemu-riscv-platforms.md` in
  `rtos/README.md`, `rtos/docs/differences.md`, `rtos/docs/gaps.md`, and
  `rtos/docs/test-plan.md`. Corrected to `../docs/...` or `../../docs/...`;
  all resolve.
- Low: `chips/esp32s3/README.md` now states ESP32-C6 support via
  `chips/esp32c6`; `apps/blood-esp32-demo/ESP32/README.md` marks the demo proof
  as S3.
- Low: root README line wrapping fixed.

Re-check verdicts on `301489c`: APPROVE for platform/BSP docs after the final
`beaea7b` wording fix; APPROVE for root README/SVG/chip README (notes only on
estimated text fit and gate re-run); APPROVE for ESP32 README/RTOS README and
differences; APPROVE for RTOS gaps/test-plan. No blocker, high, or medium
findings remain open.

Author verification: `blood check` ok; `blood lint` 0 findings; full
`blood test` 557/557; `blood test rtos` 91/91 (Blood 0.0.29 fork compiler with
sealed std store `BLOOD_STD_STORE=/tmp/stdstore-v29-rv64`). Active docs/SVGs
re-swept for stale "not claimed", "in progress", "honest", and "planned"
wording; historical review records left unchanged.
