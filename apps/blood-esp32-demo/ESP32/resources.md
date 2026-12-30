# Resources

All links checked 2026-12-23. Vendor text on the old wiki lags the hardware
(V1 parts and a copied QMI8658 reference); prefer the docs site, schematics,
and the demo repository's V2 files.

## Board (Waveshare ESP32-S3-Touch-LCD-1.85C / -BOX / -BOX-EN)

- Docs site (authoritative, version identification, V1 vs V2 table, pin
  differences, interface pinouts): https://docs.waveshare.com/ESP32-S3-Touch-LCD-1.85C
- Old wiki (some V1/stale text; ESP-IDF/Arduino setup and FAQ):
  https://www.waveshare.com/wiki/ESP32-S3-Touch-LCD-1.85C
- Product page (SKUs 30683 standard, 30684 BOX, 30685 BOX-EN):
  https://www.waveshare.com/esp32-s3-touch-lcd-1.85c.htm
- Official demo repository: https://github.com/waveshareteam/ESP32-S3-Touch-LCD-1.85C
  - `hardware/schematics/ESP32-S3-Touch-LCD-1.85C-V1--Schematic.pdf_.pdf`
  - `hardware/schematics/ESP32-S3-Touch-LCD-1.85C-V2--Schematic.pdf_.pdf`
  - `hardware/dimensions/ESP32-S3-Touch-LCD-1.85C-dimension.pdf`
  - `ESP-IDF/ESP32-S3-Touch-LCD-1.85C-Test/` (current V2 ESP-IDF demo:
    ST77916 driver + init tables, CST816, TCA9554PWR, PCF85063, BAT ADC,
    SDMMC, ES8311/ES7210 board init, LVGL 8.3, ESP-SR)
  - `Arduino/examples/` (`01_lvgl_example`, `02_RTC_PCF85063`,
    `03_audio_out_no_tf`, `04_SDMMC_Test`, `05_audio_out_tf`,
    `06_AnalogRead`, `07_WiFi_http_Client`, `08_esp_sr`, `DLNA`)
  - `firmware/README.md` (V1 vs V2 factory bins, offsets, SHA-256)

## Espressif documentation and tools

- ESP32-S3 datasheet (v1.6 copy):
  https://files.waveshare.com/wiki/common/Esp32-s3_datasheet_en.pdf
  (original: https://www.espressif.com/sites/default/files/documentation/esp32-s3_datasheet_en.pdf)
- ESP32-S3 Technical Reference Manual:
  https://www.espressif.com/sites/default/files/documentation/esp32-s3_technical_reference_manual_en.pdf
  (Waveshare mirror: https://files.waveshare.com/wiki/common/Esp32-s3_technical_reference_manual_en.pdf)
- ESP-IDF docs for ESP32-S3: https://docs.espressif.com/projects/esp-idf/en/latest/esp32s3/
- ESP-IDF source and releases: https://github.com/espressif/esp-idf
  (latest release seen: v6.1.1, 2026-11-16)
- ESP-IDF programming guide sections to read first: startup/bootloader,
  partition tables, memory types (`heap_caps`, DMA), SPI master, `esp_lcd`,
  I2C master, I2S, SDMMC host + FATFS, ADC oneshot/calibration, LEDC, GPIO,
  interrupt allocation, Wi-Fi, NimBLE/BLE, USB Serial/JTAG console, sleep
  modes/ULP, JTAG debugging, secure boot/flash encryption.
- `esptool`: https://github.com/espressif/esptool

## Chips on the board (datasheets / register maps)

- ST77916 LCD controller: vendor init sequence and register usage are in the
  Waveshare demo `main/LCD_Driver/ST77916.c` and
  `main/LCD_Driver/esp_lcd_st77916/esp_lcd_st77916.c`; search "ST77916
  datasheet" from Sitronix for full register reference.
- CST816S touch: https://files.waveshare.com/wiki/common/CST816S_Datasheet_EN.pdf
  and register description:
  https://files.waveshare.com/wiki/common/CST816S_register_declaration.pdf
- PCF85063A RTC: https://files.waveshare.com/wiki/common/PCF85063A.pdf
  (the wiki page mislabels this link as PCM5101)
- ES8311 codec, ES7210 ADC: register maps are in the official demo's
  `Arduino/libraries/es8311/es8311_reg.h` and `es7210` drivers and the
  `esp_codec_dev` component; get full datasheets from Everest Semiconductor.
- TCA9554PWR I/O expander: register map is in
  `main/EXIO/TCA9554PWR.c` / Arduino `TCA9554PWR.cpp`.
- W25Q128JVSI 16 MB flash: Winbond datasheet.
- NS4150B audio amplifier (V2); NS8002, PCM5101A, ICS-43434 (V1 only):
  vendor datasheets. QMI8658A datasheet is linked on the wiki but **no
  QMI8658 is present on this board**.
- ETA6098 charger and MP1605GTF-Z buck: schematic annotations and vendor
  datasheets.

## Blood compiler / language references (local checkout)

- General repo rules: `AGENTS.md` in the Blood compiler repository
- Compiler workflow: `docs/compiler-workflow.md` in the Blood compiler repository
- Target table and CLI targets: `docs/targets.md` in the Blood compiler repository
  and `compiler/codegen/target_profile.blood`
- Target contract/runtime: `compiler/codegen/target_contract.blood`
- Type layout and C ABI: `compiler/codegen/layout.blood`,
  `compiler/codegen/abi.blood`
- LLVM emission: `compiler/llvm/` and `compiler/llvm/AGENTS.md`
  (runtime in `compiler/llvm/runtime/`, notably `freestanding.blood` and
  `wasm.blood`)
- In-process libLLVM loader and object emission:
  `compiler/emit/libllvm.blood`,
  `compiler/emit/libllvm/locate.blood`
- Linking/toolchain: `compiler/drive_core/target.blood`,
  `compiler/drive_core/link_policy.blood`, `compiler/drive_core/toolchain/`
- C FFI and exports: `docs/guide/ffi.md` in the Blood compiler repository
- Freestanding 32-bit precedent: `compiler/llvm/runtime/freestanding.blood`
  and `compiler/llvm/runtime/wasm.blood`
- Skill and language guide: ~/.blood/default/share/skill/SKILL.md

## Espressif LLVM fork

- Repository: https://github.com/espressif/llvm-project
- Branch with Xtensa sources inspected: `release/esp_23.x`
- Latest release tag seen: `esp-22.1.4_20260825` (check branch vs tag)
- Key files inspected online:
  - `llvm/lib/Target/Xtensa/` (Xtensa backend, `XtensaProcessors.td`,
    `XtensaSubtarget.cpp`, `XtensaCallingConv.td`, `XtensaISelLowering.cpp`)
  - `llvm/lib/TargetParser/TargetDataLayout.cpp` (Xtensa layout string)
  - `clang/lib/Basic/Targets/Xtensa.cpp` / `Xtensa.h`
  - `clang/test/CodeGen/Xtensa/xtensa-abi.c`, `xtensa-short-call.c`

## Community references (unofficial, not relied on for pin facts)

- `avisalmon/ESP32BOX`, `p4ku/ESP32-S3-Touch-LCD-1.85C-AI`,
  `northengine-lab/esp-claw-waveshare-1.85c` (found via GitHub search for the
  board name; useful for examples, verify against schematics before use).

## Reference implementation notes

- Blood fork [jasontally/blood](https://github.com/jasontally/blood), branch
  `pureblooded-target`: target row/capabilities in
  `compiler/codegen/target_profile.blood`, runtime
  `compiler/llvm/runtime/xtensa.blood`, linker script
  `compiler/drive_core/toolchain/xtensa_ld.blood`, `std/hw.blood` volatile
  MMIO, target guide `docs/xtensa.md`, example `examples/esp32s3/`, and
  `docs/pureblooded-target.md` for `std.port`/`std.target`/`@section`.
- Blood compiler built from that fork branch, with a sealed std store set
  through `BLOOD_STD_STORE`.
- ICHOR demo and build instructions in this repository (`README.md` has the
  device profile, pure-Blood build, checks, and flash commands).
- PureBloodedRTOS, PureBloodedPlatform, PureBloodedESP32S3, and
  PureBloodedBSP provide the pure-Blood runtime, drivers, board support, and
  RTOS used by the demo; see the top-level README for links.
- Never flash without a backup; keep a backup of the factory image before flashing.
