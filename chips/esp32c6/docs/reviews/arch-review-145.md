# Architecture review 145: C6 LPPERI hardware RNG binding

Reviewed together with apps/PureBloodedDeviceVerify/ble_crypto.blood by fresh
Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`): `chips/esp32c6/trng.blood`
complete (LPPERI base 0x600B2800, CLK_EN bit24 enable, DATA +0x8, XOR of three
samples with cycle spin; documented ceiling: no startup health-test suite yet).

Verdict as part of crypto re-review: APPROVE WITH NOTES. No blocker/high/medium.
Info: register addresses come from ESP-IDF ESP32-C6 headers; hardware pairing
path completed encryption (`status=0`) and C6 reported paired=1; entropy quality
is not measured, and long-term secrets need TRNG health tests.
Author validation: check ok, lint 0 findings, root blood test 421 passed; image
de16f8bd238c97720f7d0be19eb0b2c2be18920ac69d098f77abae688bda500e, 60 s gate
passed, boot capture green.
