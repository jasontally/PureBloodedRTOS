# Architecture review 13 — ESP32-S3 radio power/clock foundation

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/radio.blood 1-113 (full); apps/PureBloodedDeviceVerifyS3/main.blood 340-375; apps/PureBloodedDeviceVerifyS3/README.md 1-92; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW radio.blood:39-47 — delay comment claimed 10 us without measurement. Fixed: comment now says heuristic MMIO spin delay.
- LOW radio.blood:101-113 — tests cover constants only; register sequence has no fake-MMIO host test. Accepted as documented low (sequence mirrors IDF S3 power-domain/clock path; hardware register readback verifies final state).
- LOW radio.blood:23-24 — trailing `;` on const lines. Fixed.
- NOTE radio.blood:71 — WiFi MAC reset mask 0 taken from S3 `periph_ll_wifi_module_enable_clk_clear_rst` header; confirmed against IDF `clk_gate_ll.h` (S3 clears mask 0, BT reset mask 0x3E08).

Checked: `pwc=0` bit17 clear; `iso=128` bit28 clear; `rst=0` BT/modem resets clear; `clk=4294764479` (`0xFFFCE7FF`) contains 0x78078F | 0x400000 | 0x8000; R handler prints all probe fields; README claims only clock/power foundation and marks PHY/MAC as not ported.

## Hardware evidence
Image SHA-256 f5f9cf380bebee6ee380c4673d8daec99df0afa40f438db4ffc00fa9c6f221c8 (rebuilt after comment/const edits, identical hash), flashed at 0x0 and verified.

Boot:
`=== DEVICE VERIFY ===`, `board=s3 devices=31 touch_id=181 button=1 imu=0 amp_off=1 i2s48=1 screen=360x360`, `rtc=1 ...`, `psram=1 pages=128`, `battery mv=8307`, `lp_core=1 lp_counter=1280`, `mp3=1 pcm=46080`, `silent=1`.

UART:
`R -> ack radio ok=1 powered=1 iso_off=1 clocks=1 bt_resets_off=1 pwc=0 iso=128 clk=4294764479 rst=0` (twice)
`H -> ack help cmd=touch|tap|status|rtc|battery|input|lp|radio|help backend=s3-partial`
`L -> ack lp ok=1 counter=1277 us=7436`

Stability: `/dev/cu.usbmodem1101` remained present for 60 s idle; 15 s serial capture after boot had no panic/WDT/backtrace/bt lines and R still passed. No blocker/high/medium findings. Gate: check ok, 493 tests passed, 0 lint findings.
