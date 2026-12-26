This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

## Project notes

- Name/repo: PureBloodedRTOS (https://github.com/jasontally/PureBloodedRTOS); package `purebloodedrtos`.

- Goal: pure-Blood FreeRTOS rewrite. No C, assembly, or other-language sources;
  no FFI to other languages. Keep the public repo self-contained.
- Reference FreeRTOS source: `~/esp/esp-idf/components/freertos/FreeRTOS-Kernel`
  (kernel + portable/xtensa) and `~/esp/esp-idf/components/freertos` (IDF wrapper
  and tests). Compare behavior there; do not copy C/assembly verbatim into this
  repo.
- Must differ from FreeRTOS only where Blood fundamentals require it; document
  each deliberate difference and why. Prefer exact FreeRTOS API/behavior and
  the upstream/ESP-IDF test corpus as the target.
- Blood compiler/stdlib checkout: `/Users/jtally/blood/blood` (target
  `esp32s3` support is on branch `esp32s3-target`; dev build at `/tmp/blood-dev`
  with `BLOOD_STD_STORE=/tmp/stdstore-new`). If a compiler/stdlib capability is
  genuinely needed for pure Blood, document the gap and coordinate before large
  changes there; avoid temporary FFI or C shims.
- Target hardware reference: ESP32-S3 (Waveshare ESP32-S3-Touch-LCD-1.85C board);
  board notes in `/Users/jtally/blood/blood-esp32-demo/ESP32/`. Do not depend on
  World Flip firmware.
