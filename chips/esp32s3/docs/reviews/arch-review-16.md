# Architecture review 16 — ESP32-S3 PHY analog-I2C primitive slice

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Round 1 was marked INCOMPLETE because the README range extended past the end of a 99-line file; a fresh round was run with exact full-file ranges.

Files read: chips/esp32s3/phy_i2c.blood 1-84 (full); apps/PureBloodedDeviceVerifyS3/main.blood 348-382; apps/PureBloodedDeviceVerifyS3/README.md 1-100 (full); skill SKILL.md 1-60.

## Round 2 verdict: APPROVE WITH NOTES

- LOW phy_i2c.blood:2 — header still claimed busy polling after wait_ready removal. Fixed: says busy-bit constant.
- LOW README.md:64-65 — same stale "busy polling" claim. Fixed.
- Earlier low findings fixed: removed unused wait_ready; extracted pure s3_phy_i2c_conf2_value / s3_phy_i2c_conf2_field_ok with unit tests; README documents CONF2 RMW side effect.

Verified: host mask 0x227 selects 0x62/63/64/67/6b; read/write command words; CONF2 value/field math; R `i2c=` calls conf2_probe; no dangling wait_ready references.

Hardware final image SHA-256 69d7637c78a21d04d530ec391fc581ae19b21afda8a6daffcc5d0c7032b6d349: boot board=s3 ... psram=1 pages=128 lp_core=1 lp_counter=1283 mp3=1 pcm=46080 silent=1; UART R `ack radio ok=1 powered=1 iso_off=1 clocks=1 bt_resets_off=1 pwc=0 iso=128 clk=4294764479 rst=0 mac=132:199:187:96:42:56 i2c=1`. Full gate: check ok, 495 tests passed, 0 lint findings. Full PHY serial init/calibration still unported.
