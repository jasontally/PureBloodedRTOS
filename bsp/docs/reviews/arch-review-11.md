# Architecture review 11: Spi.write_command_dma implementation and pins

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: FakeSpi
write_command_dma is a no-op (fine for compile coverage); reviewer did not
re-read Platform trait signature, but BSP check/test against pinned Platform
331f32eb passed and the 7-parameter signature matches. All Platform pins and
lock verified at expected commits.

Changes:
- `boards/waveshare_esp32s3_touch_lcd_1_85c/board_tests.blood`: FakeSpi
  implements `write_command_dma` no-op.
- All BSP package.blood Platform pins move to
  331f32eb410e015a5d97153e9926e3521f3d9a9d.
- C6 board package pins ESP32-C6 6a8e41836ca54fc0d6743fc45c9b0404ce91eaa1.
- `package.lock` refreshed.

Evidence:
- `blood-dev-new test --frozen`: 15/15 passed; check ok; lint 0 findings.
