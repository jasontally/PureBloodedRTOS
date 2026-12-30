# Architecture review 2: WiFi/BLE compact UI and display-fix dependency bump

Fresh Haiku 5.5 reviews (fork toolchain):
- `verify.blood` 1-380, 380-684 and `font.blood` 1-80: APPROVE WITH NOTES.
- `render.blood` 1-427, `main.blood` 1-270, `README.md`, `package.blood`:
  APPROVE WITH NOTES.
- Post-review fixes: APPROVE WITH NOTES. Gates run clean: test 7/7, check ok,
  lint 0.

Resolved:
- Added WiFi scan ok/fail and BLE advertise/pair failure-path tests.
- Clamped charset index modulo in renderer; guarded picker box y subtraction.
- Removed unused main constants; README updated for six-tile menu and
  WIFI/BLE screens plus NO RADIO backend-missing behavior.

Scope added:
- Six-tile menu: MIC, TONE, TOUCH, REG, WIFI, BLE.
- Compact WiFi input: charset picker PREV/NEXT/ADD/DEL/FIELD/SCAN/CONNECT/BACK,
  24-char SSID/password buffers, masked password display.
- BLE screen: ADV, PAIR, BACK; state/code/pair counters.
- Radio backends not implemented: live actions log `ok=0 backend=missing` and
  display `NO RADIO`; no success is faked.

Dependency pins updated to BSP 89eef8e (C6 d466769 display fix).
Hardware boot after flash: `=== DEVICE VERIFY ===`, screen=368x448, mic ok=1,
touch_sim hits=2 ok=1, silent=1; no panic/WDT/backtrace.
