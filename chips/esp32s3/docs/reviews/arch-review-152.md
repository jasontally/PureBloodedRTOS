# Architecture review 152 — ESP32-S3 Wi-Fi MAC clock enable and RX-list pointer latch

Reviewer: two fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read:
- skill SKILL.md 1-216 (EOF)
- chips/esp32s3/radio.blood 10-122 (full file)
- chips/esp32s3/wifi.blood 1-159 (full file)
- apps/PureBloodedDeviceVerifyS3/main.blood 380-420
- apps/PureBloodedDeviceVerifyS3/README.md 1-130 (incl. 18-26, 54-70, 108-122)

## Verdict: APPROVE WITH NOTES (both reviews)

Code review verified:
- S3_WIFI_CLK_MAC_MASK 0x1040 (bits 6/12) disjoint from common/PHY/RNG/BT masks; included in clock enable RMW, probe expectation, and test.
- Latch probe pulses +0xC00 bit4 high then low, writes +0x088=0x12340, reads +0x08C, restores old base; mock falling-edge model, true path, and ignore_latch false path agree.
- Register addresses/expected version/masks match; no FFI/unsafe; pure Blood and visibility rules followed.

LOW notes (accepted, no blocker/high/medium open):
- wifi.blood:44-63 probe does not pre-check clocks_on; clock-off returns false (no false pass).
- wifi.blood:40,60-61 restore of old_base is documented best-effort; add readback check when MAC path is ported.
- radio.blood:79-85 tests pin constants only; add mock-MMIO clock write test when extending radio layer.
- wifi.blood:58 100-read spin is a heuristic settle delay, not measured.
- README:63-64 register facts confirmed against wifi.blood in code review.

Hardware evidence (attached S3): ack radio ... clk=4294967295 rst=0 ... ble_ver=151001856 ble_core=1 rf_init=1 bb_init=1 wifi_mac=1; port stayed 60s; release artifact restored hash 1355448c with 60s port and clean 15s boot capture.
Gate in isolated worktree: check ok, 670 passed, 0 lint findings.
