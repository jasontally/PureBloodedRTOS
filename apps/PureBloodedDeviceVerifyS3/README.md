# PureBloodedDeviceVerifyS3

ESP32-S3 baseline of the shared DeviceVerify image
(Waveshare ESP32-S3-Touch-LCD-1.85C V2, 360x360 ST77916/CST816).

Reuses `purebloodeddeviceverify` for the UI layout, state machine, renderer,
touch shim, registration checks, and UART command parser. This package supplies
the S3 board layers and keeps the amplifier off at boot.

Validated on hardware:

```text
=== DEVICE VERIFY ===
board=s3 devices=31 touch_id=181 button=1 imu=0 amp_off=1 i2s48=1 screen=360x360
rtc=1 year=2027 month=1 day=1 hour=12 min=34 sec=56
psram=1 pages=128
battery mv=8301
lp_core=1 lp_counter=1285
mp3=1 pcm=46080
silent=1
H -> ack help cmd=touch|tap|status|rtc|battery|input|lp|radio|help backend=s3-partial
R -> ack radio ok=1 powered=1 iso_off=1 clocks=1 bt_resets_off=1 pwc=5525520 iso=2860535936 clk=4294967295 rst=0 mac=132:199:187:96:42:56 i2c=1 i2c_r=1 reg=0 i2c_rw=1 phy_regs=15 init1=1 ble_ver=151001856 ble_core=1 rf_init=1 bb_init=1 wifi_mac=1
S -> ack status screen=0 frame=...
P 93 117 -> touch_sim runs=1 hits=2 ok=1 (TOUCH tile)
P 265 117 -> reg_start points=5 tol=40 (REG tile)
P 180 322 -> back_to_menu
P 93 78 -> mic runs=1 peak=32713 nonzero=1526 sumsq=... ok=1 backend=s3-es7210
P 265 78 -> tone runs=1 ok=1 silent_restored=1 source=mp3 backend=s3-es8311
```

Microphone capture uses the ES7210 dual-mic ADC on I2S1 RX (48 kHz) and the
tone tile plays the carried 100 Hz..16 kHz MP3 sweep through ES8311 at
volume 50, then always restores mute, volume 0, and amplifier off. The S3
target has a fixed 32 KiB Xtensa compiler heap, so the decoder runs once at
boot on the 64 KiB main stack (before the RTOS starts) and writes 46,080
zero-extended i16 samples into PSRAM at 0x3D000000 (`audio.decode_mp3_to_pcm_u32`
with a `runtime.Memory`-validated PSRAM slice). Boot logs `mp3=1 pcm=46080`,
confirming the 40-frame/15380-byte/48 kHz mono asset summary and the decoded
sample count; the tone tile reads the PSRAM PCM (`source=mp3`).

RTC check: PCF85063 is written with 2027-01-01 12:34:56 weekday 5 and read
back at boot and on UART `K` (`rtc=1 year=2027 month=1 day=1 hour=12 min=34
sec=56`, `ack rtc ok=1 ...`).

Battery ADC check: reads ADC1 channel 7 (12 dB) and applies the 3.0/0.9945
divider; boot logs `battery mv=...` and UART `A` replies
`ack battery mv=8298 ok=1` when a sample below 12 V is returned (the bench
board reads ~8.3 V with no battery connected, so the raw value is reported
rather than a percentage).

UART (USB-Serial-JTAG, 115200 8N1): `H` help, `S` status, `K` RTC self-test,
`A` battery ADC, `L` ULP-RISC-V liveness self-test (`ack lp ok=1 counter=... us=...`, ~7.5 ms), `R` radio modem power/clock probe, `G` live BOOT button + raw CST816 touch sample, `T <x> <y> <down>`, `P <x> <y>` simulated tap.

Radio power/clock foundation: `chips/esp32s3/radio.blood` ports the
ESP-IDF S3 modem power-domain and Wi-Fi/BT/PHY clock/reset sequence (clear
RTC_CNTL WIFI_FORCE_PD/FORCE_ISO, pulse the SYSCON modem reset field while the
common clock is on, then enable common/PHY/RNG, BT baseband/LC, and Wi-Fi MAC
clock bit6 plus legacy bit12, and release BT baseband/MAC/LP resets). It also
brings up the RW-BLE gen1 core at
0x60031000 (`chips/esp32s3/ble.blood`): sets SYSTEM_BT_LPCK_DIV_INT/FRAC to
XTAL/40 and reads VERSION at 0x60031004 (`ble_ver=151001856` = 0x09001B00,
`ble_core=1`). `chips/esp32s3/wifi.blood` resets the MAC block, pulses the
RX descriptor-list latch (+0xC00 bit4 high then low), loads base 0x00012340,
and verifies RX_NEXT (+0x08C) latches it (`wifi_mac=1`). UART `R` replays it
and verifies the register state:
`ack radio ok=1 powered=1 iso_off=1 clocks=1 bt_resets_off=1 pwc=5525520 iso=2860535936
clk=4294967295 rst=0 mac=132:199:187:96:42:56 i2c=1 i2c_r=1 reg=0 i2c_rw=1 phy_regs=15 init1=1 ble_ver=151001856 ble_core=1 rf_init=1 bb_init=1 wifi_mac=1` (decimal bytes of the
factory base MAC 84:c7:bb:60:2a:38, read by `chips/esp32s3/efuse.blood` from
the S3 MAC_0/MAC_1 eFuse words; the same file derives the IDF default
STA/AP/BT/ETH offsets +0/+1/+2/+3 for future interface setup).
`chips/esp32s3/phy_i2c.blood` begins the PHY port with the libphy
`ram_get_i2c_hostid` host selection, CONF2 preamble, analog-I2C command words,
busy polling, read/write/readback on a documented init register, and a
read-only probe; `R` applies and verifies the CONF2 preamble (`i2c=1`, with a
read-modify-write side effect on CONF2 `0x6000E048` on every access), reads
block 0x6B register 0 (`i2c_r=1 reg=<value>`), and on block 0x67 register 28
(`phy_i2c_init2`'s calibration register) reads, writes inverted bit 0, verifies
the new value, restores the original, and verifies the restore (`i2c_rw=1`).
The probe also exercises the PHY register helpers: it toggles SYSCON bit1 and
restores it, applies `open_i2c_xpd`, verifies the defined RTC_CNTL
ANA_CONF/OPTIONS0 bits, and restores the originals, logging a 4-bit
`phy_regs` mask (`15` = all on/off/ana/opt checks pass; bit29 of the ROM
open_i2c_xpd pattern is reserved and reads back zero). The radio probe then
opens the I2C analog rails, runs the ported `ram_phy_i2c_init1` with the
default `phy_param` image (CONF2/mst0 update, ten parallel master writes,
CONF2 restore, block 0x69 reg4 read, SAR2 init fallback), and logs
`init1=1` when every step succeeds; hardware reports `init1=1`. It then sets
`phy_param[0x2A6]` (libphy `phy_bbpll_en_usb`) so BBPLL init preserves the USB
clock, arms the RTC watchdog, runs the ported `rf_init` sequence with the
default `phy_param` image, re-arms the RTC watchdog, runs the ported
`s3_phy_bb_init` calibration/init sequence (set_pbus_mem/TX gain+DC/pwdet/
TX cap/frequency data/power offset/TX power control/TX IQ/txrate power/BT gain/
temperature/RX table/saturation/RX gain table/ROM PHY init/11b/seed/AGC/
2448 MHz spur/noise floor/channel 11), disables the watchdog on completion, and
logs `rf_init=1 bb_init=1`; hardware reports `rf_init=1 bb_init=1`. This is the
clock/power, MAC, analog-I2C, RF-init, and baseband-init foundation: the
Wi-Fi/BLE MAC/controller paths are not ported yet.

LP-core check: loads the carried Blood ULP-RISC-V self-test image into RTC
slow memory (HP 0x5000_0000, ULP offsets 0..0x1FFF), resets and starts the ULP
core through RTC_CNTL, and proves liveness by observing the shared marker and
counter advance; boot logs `lp_core=1 lp_counter=...`. UART `L` rechecks it
(reset and rerun); the boot check is bounded to two attempts.

PSRAM check: initializes and maps the 8 MiB octal PSRAM at 0x3D000000 and
probes the mapped window; boot logs `psram=1 pages=128` only on success
(`pages` is the mapped 128 x 64 KiB pages; failure logs `psram=0` and no
pages). The probe proves the first page is reachable, not full capacity; the
MP3 PCM buffer uses the first 184,320 bytes of this mapping.

Board scan also logs the CST816 chip ID (`touch_id=181` = 0xB5) and BOOT
button GPIO0 idle level (`button=1`, released high; 0 pressed; `err` on GPIO failure).

Motion tile probes the QMI8658 address 0x6B and logs
`motion ok=0 backend=absent-imu` on this board (no IMU populated); if a sensor
responds it reports `unsupported-imu`.

Not yet ported on S3: the Wi-Fi MAC DMA/scan/TX/RX paths and the BLE
MAC/advertising/connection procedures. Ported and hardware-verified:
init1, analog-I2C, radio power/clock, BLE core LP-clock/version probe,
MAC RX-list pointer latch, `rf_init`, `bb_init`, and PHY helper probes.
Wi-Fi and BLE tiles still log `ok=0 backend=missing`.

Build (the linker reserves a 64 KiB main stack for the boot-time MP3 decode):

```sh
blood build --target esp32s3 --opt=s \
  --linker-script apps/PureBloodedDeviceVerifyS3/linker.ld \
  purebloodeddeviceverifys3.main -o /tmp/deviceverify-s3.elf
```
