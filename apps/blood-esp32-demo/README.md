[![blood-esp32-demo — Crimson Eclipse demo for the round 360 board](assets/og.svg)](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/blood-esp32-demo)

# Blood — ESP32-S3 demo

![Blood demo on ESP32-S3 and ESP32-C6](../../assets/blood-demo-s3-c6.gif)

A Blood-language demo and game for the **Waveshare ESP32-S3-Touch-LCD-1.85C V2**
(round 360×360 touch display, ES8311 speaker output, ES7210 dual microphones).

The visuals, fluid simulation, UI/game state machines, device protocols, startup,
RTOS tasks, and audio DSP are written in [Blood](https://github.com/anomalyco/blood)
on the PureBlooded stack:
[PureBloodedRTOS](https://github.com/jasontally/PureBloodedRTOS),
[PureBloodedPlatform](https://github.com/jasontally/PureBloodedRTOS/tree/main/platform),
[PureBloodedBSP](https://github.com/jasontally/PureBloodedRTOS/tree/main/bsp), and
[PureBloodedESP32S3](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32s3).
The firmware is **zero-FFI**: no C, assembly, ESP-IDF, or FFI code remains, and
the package has no `ffi: Ffi {}` entry, no `std.Unsafe`, and no
`std.ffi.ForeignBuf` slices. Fixed framebuffer, PSRAM, and DMA memory is opened
through `runtime.Memory` and `std.mem.OwnedMemory` against a root-owned
`std.mem.MemoryMap`; every address, size, and alignment is capability-checked.
The firmware pins Blood **0.0.29** and builds against the public
[jasontally/blood](https://github.com/jasontally/blood) fork branch
`pureblooded-target`.

**Platform status:** tested on the Waveshare ESP32-S3-Touch-LCD-1.85C board
with an **ESP32-S3 (dual-core Xtensa LX7)** and the Waveshare
ESP32-C6-Touch-AMOLED-1.8 V2 board with an **ESP32-C6 (single-core 32-bit
RISC-V, RV32IMAC)**.

See [docs/performance.md](docs/performance.md) for the latest hardware profile:
about 49 FPS at frame 60 with a ~20-25 ms frame, unchanged frame hashes, and
the zero-FFI/memory-capability audit. Recent optimizations include a
column-major water compositor, a clamp-free blend fast path, overlapped
asynchronous display DMA, and dirty-tile background restore.

## What it does

- **Eclipse and liquid pool:** a dark eclipse over a 48×24 wave-simulated blood pool,
  with caustic light, reflections, glints, falling drips, bubbles, and splash rings.
- **Crimson Synth:** a 32 kHz stereo water/noise synth with sub drone, filtered pad,
  night wind, waterphone strikes, and bubble/ripple layers. Volume is controlled by
  the **BOOT** button and the ES8311 DAC.
- **Touch:**
  - In ambient demo mode, tap **above** the waterline to drop a drip; tap **below**
    the waterline to make a ripple/plop; drag below the surface to stir the liquid.
  - Press and hold **stationary** for ~0.7 s on the screen to start **Ichor Skimmer**.
    An ambient pill (`HIDDEN GAME: HOLD TO PLAY`) advertises the hidden game.
- **Ichor Skimmer (side-scroller game):**
  - Simulation advances on elapsed time (`P_DT_Q8`), so speed, jumps, obstacle
    spacing and crash pause match across frame rates.
  - Tap anywhere to jump the ivory blood-drop skimmer.
  - Jump over luminous ripple crests, bubble clusters, and splash columns.
  - Collect floating motes for bonus points.
  - `SCORE` / `BEST` appear at the top left; `TAP TO JUMP` and `SPLASH` show as hints.
  - After ~10 s with no touch, the game returns to the ambient demo automatically.
    `BEST` is kept for the session.
- **Sound-reactive ripples:** when playback volume is **0% (muted)**, the ES7210
  microphones drive surface ripples and a small 4-bar VU meter in the HUD. At any
  volume above 0% this path is gated off so the device's own speaker cannot trigger it.
- **HUD/status:** FPS, battery voltage/percent icon, RTC time, auto-dim after ~6 s idle,
  BOOT-button volume overlay (0–100 in 5% steps).
- **Branding:** `BLOOD` in Anton 700 and `language` / `ESP32 Demo` in OpenMono Kinky 400,
  rasterized from the blood-lang.org web fonts.

## Controls

| Input | Ambient demo | Ichor Skimmer game |
| --- | --- | --- |
| Tap above waterline | Spawn falling drip + plink | Jump |
| Tap below waterline | Liquid ripple/plop + splash | Jump |
| Drag below waterline | Stir the pool | — |
| Hold stationary ~0.7 s | Start the game | No effect (prevents accidental exit) |
| No touch for ~10 s | — | Return to ambient demo (keeps `BEST`) |
| BOOT tap | Volume +5% | Volume +5% |
| BOOT hold | Volume −5% (repeats) | Volume −5% (repeats) |
| RESET | Hardware reset | Hardware reset |

## Hardware

- **Board:** Waveshare ESP32-S3-Touch-LCD-1.85C **V2** (ESP32-S3R8, 16 MB flash, 8 MB PSRAM).
- **Display:** 360×360 ST77916 round LCD over QSPI.
- **Touch:** CST816 capacitive touch controller.
- **Audio:** ES8311 DAC → NS4150B amplifier → speaker; ES7210 dual ADC/microphones on
  the shared I2S1 bus (full-duplex).
- **RTC:** PCF85063.
- **Battery:** ETA6098 charger + MX1.25 2-pin 3.7 V Li-ion connector and a battery
  switch. A battery is optional for USB-powered operation. If you want to run
  unplugged, install a 3.7 V LiPo (check polarity) and turn the battery switch **ON**;
  the HUD can show the charger's open-circuit voltage (~4.2 V) even with no battery
  installed. The charging LED is lit while charging and off when full.
- **Serial:** USB Serial/JTAG at **115200 baud** (`idf.py monitor`).

## Repository layout

```
blood/                 Pure Blood application source
  demo.blood           visuals, fluid simulation, Crimson Synth, game, UI
  platform.blood       board protocols, touch/BOOT/volume/auto-dim, app state machine
  bsp_hw.blood         Bsp hardware layer over PureBlooded drivers/BSP
  firmware.blood       RTOS tasks, audio ring, serial logs, entry point
  memory.blood         PSRAM/DMA memory layout
  linker.ld            ESP32-S3 flash-XIP linker layout
  panel_table.blood    ST77916 V2 initialization table
  package.blood / package.lock
docs/reviews/          review records kept during development
shots/                 device captures and audio/video evidence
ESP32/                 board research notes (pinout, hardware, programming)
```

## Build and flash

The firmware needs a Blood compiler with the `esp32s3` target and the
`std.hw`, `std.target`, `std.port`, and `@section` primitives, plus its sealed
std store. These are not in a released compiler yet. They are published on the
public fork [jasontally/blood](https://github.com/jasontally/blood), branch
`pureblooded-target` (based on Blood v0.0.29). Clone it, check out the branch,
build the compiler, and seal the store:

```sh
git clone https://github.com/jasontally/blood.git
cd blood
git checkout pureblooded-target
blood build --dev blood.drive.main -o /path/to/blood-dev
/path/to/blood-dev build --std-store /path/to/stdstore
```

The app depends on the PureBlooded projects by pinned Git revisions in
`blood/package.blood` / `package.lock`; run `blood pkg lock` after changing
pins. Build from `blood/`:

```sh
export BLOOD_STD_STORE=/path/to/stdstore
BLOOD=/path/to/blood-dev
$BLOOD build --target esp32s3 --opt=s \
  --linker-script linker.ld blooddemo.main -o out/blooddemo.elf
```

The result is a standalone pure-Blood ESP32-S3 ELF image (internal IRAM/DRAM
image at 0x0, assets region unused). Wrap it as an ESP32-S3 flash image with an
ESP32-S3 image wrapper, then flash the wrapped image at `0x0` with `esptool`:

```sh
esptool --chip esp32s3 -p /dev/cu.usbmodem101 -b 115200 \
  --before default-reset --after hard-reset write-flash \
  --flash-mode dio --flash-size 16MB --flash-freq 80m 0x0 out/blooddemo.bin
```

Adjust the serial port to your board (ESP32-S3 native USB-Serial/JTAG).
Serial logs use USB-Serial-JTAG at 115200 baud.

### Checks

From `blood/`:

```sh
$BLOOD check .
$BLOOD lint .
$BLOOD test .
```

### Known limitation

The ES7210 microphone I2S RX path is not yet wired in `bsp_hw.blood` (`audio_read`
returns 0), so muted-mode microphone-reactive ripples are inactive. Display,
touch, BOOT volume, RTC, battery approximation, Crimson Synth, and Ichor Skimmer
run on the PureBlooded platform.

## Evidence

Device captures and measurements are in [`shots/`](shots/):

- `shots/blood_v14_ichor_skimmer.png` / `.mp4` — side-scroller game (skimmer, obstacles,
  motes, `SCORE`/`BEST` HUD).
- `shots/blood_v13_sound_reactive.png` / `.mp4` — muted-mode microphone-driven ripples
  and HUD VU meter.
- `shots/blood_v12_device.png` — battery icon and auto-dim audit.
- `shots/blood_v11_volume_overlay.png` — volume overlay.
- `shots/blood_v10_device.png` / `shots/blood_v10_touch_demo.mp4` — branded demo.
- Additional audio captures and earlier iterations are also in `shots/`.

## Credits and inspiration

This demo builds on and takes inspiration from these projects:

- [Blood](https://github.com/anomalyco/blood) — the language, compiler,
  standard library (`std.mem.OwnedMemory`, `std.hw`, `std.target`, `std.port`,
  `@section`), and the blood-lang.org visual identity/fonts (Anton 700,
  OpenMono Kinky 400) used for the on-device branding.
- [PureBloodedRTOS](https://github.com/jasontally/PureBloodedRTOS),
  [PureBloodedPlatform](https://github.com/jasontally/PureBloodedRTOS/tree/main/platform),
  [PureBloodedESP32S3](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32s3), and
  [PureBloodedBSP](https://github.com/jasontally/PureBloodedRTOS/tree/main/bsp) — the
  pure-Blood RTOS, platform, live layers, board package, and `runtime.Memory`
  capability model the firmware runs on.
- [Waveshare ESP32-S3-Touch-LCD-1.85C](https://github.com/waveshareteam/ESP32-S3-Touch-LCD-1.85C)
  — board pinout, schematics, and the official ESP-IDF/Arduino demos that
  served as hardware and register references for the pure-Blood ST77916,
  CST816, ES8311, ES7210, TCA9554, PCF85063, backlight, and battery support.
- [Espressif ESP-IDF](https://github.com/espressif/esp-idf) and
  [FreeRTOS-Kernel](https://github.com/espressif/esp-idf/tree/master/components/freertos/FreeRTOS-Kernel)
  — ESP32-S3 hardware documentation and the platform/RTOS behavior references
  for the PureBlooded stack.
- [Espressif LLVM](https://github.com/espressif/llvm-project) — the
  `esp-clang` Xtensa toolchain used by the Blood `esp32s3` target.
- [esptool](https://github.com/espressif/esptool) — ESP32-S3 image wrapping
  and flashing.

## Notes and limitations

- The Blood `esp32s3` target is experimental. The firmware uses the pure-Blood
  platform runtime, linker script, and RTOS; no ESP-IDF code or libraries are
  linked into it, and no `ffi: Ffi`, `std.Unsafe`, or `std.ffi.ForeignBuf` is
  used. Fixed memory uses `runtime.Memory` / `std.mem.OwnedMemory`.
  Compilation uses Espressif `esp-clang` (set `BLOOD_CC` or let the compiler
  discover it under `~/.espressif/tools/esp-clang`).
- The board's standard version may not include a battery; see the battery note above.
- Sound-reactive behavior requires the ES7210 microphones and is intentionally active
  only at 0% volume to avoid speaker feedback.
- Both Waveshare boards are verified: ESP32-S3 (Xtensa LX7) on the round
  360×360 LCD and ESP32-C6 (RISC-V RV32IMAC) on the 368×448 AMOLED.

## Stack layers

See [Stack layers](../../README.md#stack-layers) in the root README for the diagram, layer map, and dependency table.
