# Architecture review 18: ESP32-C6 dependency pin bump

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`):
1. First read of board package before edit: CHANGES REQUESTED (pin still old).
2. Re-review after edit: APPROVE. Board package line 8 updated to full SHA
   7f3228f6e160ab83260150c3313e6fc7c6fe42f5; package.lock commit matches and
   lists transitive boot dependency. No findings.

Changes:
- `boards/waveshare_esp32c6_touch_amoled_1_8/package.blood`: bump esp32c6
  pin b020df3 -> 7f3228f (RF I2C/PLL helpers, modem PMU RF_PWC power, C6
  linker vector-table placement). `package.lock` refreshed via pkg lock
  (5 verified deps).

Gate: `blood-dev-new9 check` ok; `lint` 0 findings.
