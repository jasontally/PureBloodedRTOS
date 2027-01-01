# PureBloodedDeviceVerifyS3

ESP32-S3 baseline of the shared DeviceVerify image
(Waveshare ESP32-S3-Touch-LCD-1.85C V2, 360x360 ST77916/CST816).

Reuses `purebloodeddeviceverify` for the UI layout, state machine, renderer,
touch shim, registration checks, and UART command parser. This package supplies
the S3 board layers and keeps the amplifier off at boot.

Validated on hardware:

```text
=== DEVICE VERIFY ===
board=s3 amp_off=1 screen=360x360
silent=1
H -> ack help cmd=touch|tap|status|help backend=s3-partial
S -> ack status screen=0 frame=...
P 93 120 -> touch_sim runs=1 hits=2 ok=1 (TOUCH tile)
P 265 120 -> reg_start points=5 tol=40 (REG tile)
P 180 322 -> back_to_menu
P 93 78 -> mic runs=1 ... ok=0 backend=missing
```

UART (USB-Serial-JTAG, 115200 8N1): `H` help, `S` status, `T <x> <y> <down>`,
`P <x> <y>` simulated tap.

Not yet ported on S3: microphone capture (ES7210), tone playback with the
FLAC sweep, Wi-Fi, BLE, motion sensor, and LP core. Those tiles or commands log
`ok=0 backend=missing`; no success is reported without hardware evidence.

Build:

```sh
blood build --target esp32s3 --opt=s \
  --linker-script apps/PureBloodedDeviceVerifyS3/linker.ld \
  purebloodeddeviceverifys3.main -o /tmp/deviceverify-s3.elf
```
