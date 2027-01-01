# Architecture review 39 — S3 PHY init1 hardware probe wiring

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_i2c_init.blood 65-110; apps/PureBloodedDeviceVerifyS3/main.blood 345-390; apps/PureBloodedDeviceVerifyS3/README.md 1-110; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- NOTE README said PHY calibration/init not ported; fixed to state init1/analog-I2C/radio power-clock/PHY helper probes are ported and hardware-verified while remaining calibration/frequency-init and Wi-Fi/BLE MAC/controller remain unported.
- Verified probe calls open_i2c_xpd, builds default PhyParam, runs s3_phy_i2c_init1(p,64), returns result; UART R appends init1=1 before CRLF; README R line matches hardware output.

Gate (isolated worktree due unrelated user WIP app load failure): check ok, 509 passed, 0 lint findings. Hardware S3 image dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 boot fields board=s3 devices=31 touch_id=181 button=1 imu=0 amp_off=1 i2s48=1 screen=360x360 psram=1 pages=128 lp_core=1 lp_counter=1285 mp3=1 pcm=46080 silent=1; UART R ack radio ... phy_regs=15 init1=1.
