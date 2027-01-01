# Blood port plan: ESP32-S3 (Xtensa LX7)

> **Implementation status (latest):** the public fork
> [jasontally/blood](https://github.com/jasontally/blood), branch
> `pureblooded-target` (based on Blood v0.0.29), has bare-metal target
> support: `TargetOsKind.None`, `ParsedEnv.Elf`,
> `TargetRuntime.BareMetal`, `CAbi.Xtensa`, `LlvmTarget.Esp32s3`, triple
> `xtensa-esp32s3-unknown` (LLVM/linker spelling `xtensa-esp-unknown-elf`),
> layout `e-m:e-p:32:32-i64:64-i128:128-n32`. Supported emits: `ir`,
> `staticlib` (with `--emit-header`), and standalone `exe` ELF
> (`--linker-script PATH`; built-in internal-SRAM linker script); `cdylib`,
> `dylib`, `host_export`, LTO, PGO, and sanitizers are refused. Compilation
> uses Espressif `esp-clang` (`--target=xtensa-esp-unknown-elf -mcpu=esp32s3
> -femulated-tls`, no `-fPIC`), discovered under
> `~/.espressif/tools/esp-clang/*/esp-clang/bin` or `BLOOD_CC`; no host LLVM
> or Xtensa libLLVM is needed. The current demo is a standalone pure-Blood
> ESP32-S3 ELF built with `--linker-script blood/linker.ld`, wrapped as an ESP
> image, and run on the PureBloodedRTOS + PureBloodedPlatform +
> PureBloodedESP32S3 + PureBloodedBSP stack; it has no C, assembly, FFI, or
> ESP-IDF code or libraries, no `ffi: Ffi {}` manifest entry, and no
> `std.Unsafe` or `std.ffi.ForeignBuf`. Fixed framebuffer/PSRAM/DMA memory is
> capability-checked through `runtime.Memory` and `std.mem.OwnedMemory` over a
> root-owned `std.mem.MemoryMap`. `std.hw.mmio_read32` / `mmio_write32` /
> `mmio_fence` provide volatile MMIO over `volatile_load_at` /
> `volatile_store_at` intrinsics. This document covers ESP32-S3 (Xtensa LX7);
> the ESP32-C6 (RISC-V) port lives in `chips/esp32c6`. The sections below are
> the original plan; where they say "proposed", "no volatile primitive",
> "staticlib refused", "C shim", or "recommended libLLVM route", this status
> block and [README.md](README.md) supersede them.

Original research goal: let Blood compile for `ESP32-S3-Touch-LCD-1.85C-BOX-EN`
at the lowest practical layer, without throwing away Wi-Fi/BLE or the board's
display/audio. The rest documents the compiler map, design options, ABI facts
and risks found while doing that research.

## 0. Recommended architecture (original proposal)

> Actual landed choice: a full bare-metal `esp32s3` target that compiles
> through Espressif `esp-clang`/`ld.lld` (staticlib, IR, standalone ELF) rather
> than an Xtensa libLLVM. Runtime is `compiler/llvm/runtime/xtensa.blood` with
> a fixed 64 KiB heap and weak `_start` for standalone ELF; `std.hw` provides
> the volatile MMIO that this section assumed was missing. See the status
> block at the top and `blood/docs/xtensa.md`.

```
Blood source (.blood)
   -> Blood BIR / LLVM IR (compiler/llvm)
   -> Xtensa-enabled libLLVM (Espressif fork)  [in-process, like today]
   -> ELF object(s), 32-bit Xtensa, windowed ABI
   -> xtensa-esp32s3-elf linker + ESP-IDF libraries / BSP
   -> app image -> esptool -> USB Serial/JTAG
```

- **Start as an ESP-IDF application containing Blood objects**, not as a
  from-scratch bootloader. ESP-IDF supplies boot, PSRAM cache init, the 16 MB
  flash layout, FreeRTOS (optional-ish), Wi-Fi/BLE blobs and `esptool`
  integration. Blood owns the application logic and, as it matures, the
  drivers.
- **Hardware boundary first is a tiny C BSP shim** exposing C functions to
  Blood through `extern service` / FFI. It wraps ESP-IDF's `driver/`, `hal/`
  and direct register writes (MMIO needs `volatile`; Blood has no general
  volatile load/store today, only `std.mem.volatile_zero`). Once Blood has
  volatile/MMIO intrinsics (or a small inline-asm block), move the drivers
  into Blood packages.
- **Use a freestanding 32-bit runtime path** modeled on the existing
  `wasm32-unknown-unknown` freestanding runtime, not the hosted POSIX runtime.
  `compiler/llvm/runtime/freestanding.blood` is already target-neutral apart
  from a page source and a few gates; it needs an Xtensa page source and
  entry/trap plumbing.

## 1. How Blood compiles today (verified in this checkout, 0.0.20)

| Stage | Where | Notes |
|---|---|---|
| Targets table | `compiler/codegen/target_profile.blood` | Closed enums: `LlvmTarget` (18 rows), `TargetArch` (`Aarch64`, `X86_64`, `Wasm32`), `TargetOsKind`, `ObjFormat` (`MachO`, `Elf`, `Coff`, `Wasm`), `CAbi` (`Aapcs64`, `SysV64`, `Win64`, `Wasm32`), `TargetProfile`. `TARGET_PROFILES: [TargetProfile; 18]`. `target_profile`, `target_names`, `spelling()`, `triple()`, `is_freestanding()`, `os_tag()`. |
| Target contract | `compiler/codegen/target_contract.blood` | `TargetId` (20 rows), `TargetRuntime` (`Posix`, `Windows`, `WasiP1`, `Freestanding`), `Fp16Mode` (`Toolchain`, `CoffHalfComdat`, `FreestandingI32`), `StderrSink`, `ErrnoProvider`, `TargetSpec`, `TARGET_SPECS: [TargetSpec; 20]`, `target_spec`, `target_id_from_parsed`. |
| CLI target wrapper | `compiler/drive_core/target.blood` | `Target` wraps `ParsedTarget`; constants `MACOS_ARM64` ... `ANDROID_ARM64`; `Target.parse`, `is_elf`, `is_wasm`, etc. `compiler/drive_core/target_tests.blood` checks all rows and names. |
| Triple parsing / layout | `compiler/codegen/target_profile.blood`, `compiler/llvm/ir.blood` | `target_from_name_or_triple`, `target_from_triple`; `shard_layout(target)` returns the LLVM `target datalayout` string; `target_ptr_width`, `target_stores_le`, `target_os_tag` etc. `compiler/codegen/target_spec_tests.blood` checks all `(TargetId, LlvmTarget, env)` pairs. |
| ABI & type layout | `compiler/codegen/layout.blood`, `compiler/codegen/abi.blood` | One layout pass for all backends; `CAbi` classifies C aggregates/slices for FFI and exports. Blood emits ordinary C calling convention definitions (LLVM default CC). |
| LLVM IR emission | `compiler/llvm/` (large area) | Emits textual LLVM IR with the target triple/datalayout; per-unit and module modes; runtime IR from `compiler/llvm/runtime/`. `compiler/llvm/AGENTS.md` documents conventions. |
| In-process backend | `compiler/emit/libllvm.blood`, `compiler/emit/libllvm/{locate,load,os}.blood` | Dynamically loads `libLLVM` (minimum major 18; handles 18–21 `LLVMParseIRInContext` and 22+ `LLVMParseIRInContext2`), uses `CreateTargetMachineWithOptions`, `TargetMachineEmitToMemoryBuffer`. Search order: `BLOOD_LIBLLVM`, `BLOOD_LLVM_DLL`, `BLOOD_CC` sibling, PATH/known paths (`/opt/homebrew/opt/llvm/lib/libLLVM.23.1.dylib`, etc.). No clang child when libLLVM is used. |
| C sources / native objects | `compiler/emit/cc.blood`, `compiler/emit/native.blood`, `compiler/drive_core/toolchain/*` | `Package` `c_sources` and FFI libraries are compiled by `clang` with target flags; linking goes through clang/ld (or wasm-ld for wasm). Toolchain probing is by Clang version/target; `--target` flags are built in `cc_target_flag_for_identity` and `link_policy.blood`. |
| Freestanding runtime | `compiler/llvm/runtime/freestanding.blood`, `compiler/llvm/runtime/wasm.blood` | Generic 32-bit freestanding allocator + libc/math/rtsys stubs; currently entered only from `WasmRtEmit` (`wasm.blood`), with target neutral bits keyed off `PtrWidth.B32` and `target_is_freestanding`. Uses `Fp16Mode.FreestandingI32`, `StderrSink.Noop`, `ErrnoProvider.FreestandingStub` for wasm32-unknown. |
| OS tagging in std | `std/os.blood` and `@target(os = ...)` | `std.os.Os` has exactly four variants (`Linux`, `MacOs`, `Windows`, `Wasm`); `os_tag()` returns 0..3; compiler checks/assumptions in `compiler/check/` mention "4 unit variants". Adding an OS means touching these plus every exhaustive match. |
| Package / build manifest | `compiler/package.blood` | New compiler source files must be added to the correct batch in load order (rule in `docs/compiler-workflow.md`). |

Current host LLVM at `/opt/homebrew/opt/llvm/lib/libLLVM.23.1.dylib` (LLVM
23.1.8) has **no Xtensa backend**, confirmed with `llc --version`. It can still
build macOS target objects for Blood today. Pointing `BLOOD_LIBLLVM` at an
Xtensa-only library would break host builds, so the Espressif libLLVM build
must include the host targets too.

### Facts from Espressif's LLVM fork (`release/esp_23.x`, inspected online)

- `llvm/lib/Target/Xtensa` exists with `XtensaTargetMachine`, subtargets
  `esp32s3` (also `esp32`, `esp32s2`, `esp8266`, `generic`), Xtensa
  calling-convention definitions (windowed by default; call0 also defined)
  and an ESP32-S3 DSP instruction set file.
- Data layout for Xtensa (`llvm/lib/TargetParser/TargetDataLayout.cpp`):
  `e-m:e-p:32:32-i64:64-i128:128-n32`.
- Clang target info defines `__xtensa__`, `__XTENSA_EL__`,
  `__XTENSA_WINDOWED_ABI__` (or `__XTENSA_CALL0_ABI__`). ESP32-S3 CPU sets
  windowed ABI, single-float FPU, MAC16/DSP, threadptr, etc.
- Clang CodeGen tests show Xtensa IR shape: pointers stay `ptr`; 16-byte
  aligned structs of 4 ints are passed as `i128` when eligible, otherwise
  `byval`; up to 6 integer args in registers a2..a7 (then stack).
- The fork's branch `release/esp_23.x` is the best match for Blood's LLVM 23
  C API (latest release tag seen was `esp-22.1.4_20260825`; verify which tag
  has the Xtensa backend and build it).

## 2. Proposed target row

Names are placeholders; keep one canonical spelling (Blood style requires one
canonical thing). Suggested:

- `LlvmTarget.Esp32s3` / short name `esp32s3` (or `esp32s3-elf`).
- Triple: prefer the GCC toolchain triple `xtensa-esp32s3-elf` for recognizability,
  but verify what clang's Xtensa target and Blood's triple parser accept. If
  clang needs `xtensa-esp32s3-unknown-elf` or `xtensa-unknown-elf`, use what
  the fork actually accepts and keep the canonical spelling explicit.
- `TargetArch.Xtensa` (32-bit little-endian, 32-bit pointers, 64-bit i64
  alignment 64 bits, i128 alignment 128 bits, natural n32).
- `ObjFormat.Elf`, `Endian.Little`, `PtrWidth.B32`.
- `TargetOsKind` needs a new variant (e.g. `EspIdfFreestanding`) or explicit
  reuse of `Unknown` if the target is freestanding-only. Do **not** reuse a
  POSIX/Linux tag: `std.os.Os` and `@target(os = ...)` gates would treat it as
  Linux and pull in POSIX code. Add a new `std.os.Os` variant and update the
  compiler's `os_tag`/`@target` logic (currently 4 variants).
- `CAbi`: add `CAbi.XtensaWindowed` (or similar). Blood functions use LLVM's
  default C calling convention; the target machine picks Xtensa windowed ABI
  for `-mcpu=esp32s3`. `CAbi` classification must describe the Xtensa
  aggregate/register rules (see above), including byval/i128 returns; use
  clang `-emit-llvm` probes like `compiler/llvm/dual_target_tear_tests.blood`
  to differential-test Blood's classification against Espressif clang.
- `TargetRuntime.Freestanding` (new `TargetSpec` row), `Fp16Mode.Toolchain`
  (single-precision FPU exists; half uses libgcc/compiler-rt helpers) or a new
  mode if helper calls need to be emitted; `StderrSink.Noop` initially or a new
  USB-Serial-JTAG sink later; `ErrnoProvider.FreestandingStub`.
- `shard_layout(Esp32s3) = "e-m:e-p:32:32-i64:64-i128:128-n32"`.
- Target CPU/features: `-mcpu=esp32s3` (or LLVM `target-cpu="esp32s3"`),
  windowed ABI, and the same code model/long-call behavior as ESP-IDF's GCC
  build (`-mlongcalls` equivalent; check LLVM Xtensa code model / literal
  section support — `XtensaSubtarget.cpp` has `-mtext-section-literals` and
  forces it for `CodeModel::Large`). Mismatched long-call/literal-pool settings
  can link but crash at runtime.

## 3. Concrete changes by area

### 3.1 Target definitions and CLI

Files to change (all matches will be found by the compiler once a new enum
variant is added):

1. `compiler/codegen/target_profile.blood`
   - Add `TargetArch.Xtensa` (+ `llvm_name` -> `"xtensa"`).
   - Add `LlvmTarget.Esp32s3`.
   - Add a `TargetOsKind` variant for the embedded target; extend
     `is_freestanding()`, `os_tag()` (new tag value, e.g. 4) and all matches.
   - Add the `TARGET_PROFILES` row (`PtrWidth.B32`, `CAbi.Xtensa...`,
     `ObjFormat.Elf`, `Endian.Little`, `CNarrowIntExt`/`CBoolExt` policy from
     ABI probe, `BlameSection.DotBloodBlame` or `Omitted`, `ErrnoKind`).
   - `target_names`, `spelling`, `triple`, `is_freestanding`, tests.
2. `compiler/codegen/target_contract.blood`
   - Add `TargetId.Esp32s3`, `TARGET_SPECS` row, `target_id_from_parsed`,
     `target_spec_for_llvm`, `TargetId.env` (needs a `ParsedEnv` value for
     this target; add `ParsedEnv.Xtensa`/`Esp` or keep `Wasm`-like neutral env
     only if parsing is adjusted; avoid a misleading name).
   - `target_spec_tests.blood`, `codegen_tests.blood`, `target_profile_tests.blood`
     compile-time assertions currently hard-code counts (18/20); update them to
     include the new row and tests.
3. `compiler/emit/cc.blood`, `compiler/emit/native.blood`, `compiler/drive_core/target.blood`,
   `compiler/drive_core/link_policy.blood`, `compiler/drive_core/toolchain/*`
   - Add target constants and target flags: for `c_sources` compiled as C,
     invoke the ESP-IDF toolchain (`xtensa-esp32s3-elf-gcc`) with IDF include
     dirs/flags (`-mlongcalls`, CPU flags) rather than host clang. For Blood's
     own IR, libLLVM compiles objects; for linking, use the Xtensa GCC driver
     (`xtensa-esp32s3-elf-gcc`) or `ld` via the driver, not Apple clang.
   - Decide how the ESP-IDF build is integrated: recommended first path is
     `--emit staticlib` producing `libblood.a` (currently staticlib support is
     only arm64 Apple and Linux ELF; add Xtensa ELF) and let ESP-IDF's CMake
     component link it. Alternative: add a "link with IDF" mode in Blood;
     avoid duplicating ESP-IDF's linker scripts/CFLAGS in Blood.
   - `--emit ir` must work early (no Xtensa libLLVM needed) so the IR can be
     compiled by Espressif clang as a probe.
4. `compiler/llvm/`
   - Add Xtensa cases to `shard_layout` in `ir.blood`, and audit target switches
     in `simd_target.blood` (ESP32-S3 SIMD is not x86/AArch64/WASM; return
     scalar/unsupported for now), `llvm_body.blood`, `abi.blood`, `lowering`
     rules that special-case Wasm32/32-bit (e.g. pointer width, GEP, atomics,
     calling-convention attrs, `noalias`, linkonce/weak).
   - Check that LLVM Xtensa lowers `llvm.trap`, `llvm.memset/memcpy`, atomics
     (`S32C1I`/libatomic), `i64` multiply/divide (libgcc/compiler-rt helpers),
     float conversions and `half` helpers; link the matching runtime
     (`libgcc` from GCC toolchain or compiler-rt) accordingly.
   - `CAbi` classification code in `abi.blood` / `llvm_caggregate` tests.
5. `std/os.blood` and `@target` handling
   - Add `std.os.Os` variant for the ESP target and update compiler checks that
     hard-code 4 variants; add `os_tag` mapping and `os_names`; gate hosted
     modules so pure std (`Vec`, `str`, `bytes`, `Map`, `Option`, `Result`,
     `std.math`, `std.json`, etc.) builds, and `std.sys.*` host services are
     either replaced by an ESP service layer or rejected at compile time.
6. Docs/tests
   - `docs/targets.md` table, CLI `--help` target lists, `skill_drift_tests`
     if verbs/help change, `compiler/drive/*target*_tests`.
   - Follow `docs/compiler-workflow.md`: add new files to
     `compiler/package.blood` batches; check/test/lint; the repo's finish gate
     and review gate apply to any code change.

### 3.2 Runtime and entry

- Add `compiler/llvm/runtime/xtensa.blood` (or `esp32s3.blood`) modeled on
  `wasm.blood`: validate target, build a `FreestandingPageSource` whose
  `grow_to_blocks` use linker-provided heap symbols or call an imported
  ESP-IDF heap function. Initially the simplest heap is a large statically
  reserved region in internal SRAM/PSRAM: e.g. linker symbols `_blood_heap_start`
  / `_blood_heap_end`, with the page source comparing `%end64` and returning
  success/failure. Later back the allocator with `heap_caps_malloc` so it
  shares memory with ESP-IDF.
- `freestanding_rt_ir` currently requires `target_is_freestanding` and
  `PtrWidth.B32`; add the Xtensa row to `is_freestanding` and call it from
  the new page source. Watch uses of `@__blood_wasm_*` symbol names (they are
  currently deliberately kept for wasm IR byte stability; new Xtensa symbols
  can be renamed or use a prefix helper if cleanly refactored).
- Entry: do not use Blood's hosted `main`. Compile the Blood application as a
  library exporting a C function (`@export("blood_app_main") pub fn ...`);
  the ESP-IDF C component's `app_main()` initializes board/BSP then calls it.
  FreeRTOS stays in the C/IDF layer for now; `std.tasks` can run inline
  single-threaded at first (`Tasks.width() == 1`, like wasm freestanding).
- Trap/diagnostic output: `llvm.trap` or C `abort()` via an imported function;
  route `stderr`/`dbg` through a small C shim to USB Serial/JTAG
  (`esp_rom_printf`/`fwrite` console) until a Blood `std.sys.Stdio` ESP backend
  exists.
- TLS/atomics/threads: start single-threaded, no TLS unless std requires it;
  add `S32C1I`-based atomics only when core 1/FreeRTOS tasks need them.
- Standard library services mapping (later):
  - `std.sys.Stdio` -> USB Serial/JTAG (and UART0 header optionally)
  - `std.sys.Fs` -> FATFS on TF card (1-bit SDMMC) + internal flash partition
  - `std.sys.Clock` -> `esp_timer` monotonic + PCF85063 wall clock
  - `std.sys.Random` -> hardware RNG (`esp_random`) 
  - Host services that assume processes/signals/network POSIX must be absent
    or reimplemented over ESP-IDF (Wi-Fi/LWIP sockets).
  - Keep `std.crypto`/`std.hash` pure code (it should work freestanding; test
    on Xtensa since it uses SIMD paths gated to host architectures).

### 3.3 Hardware boundary and MMIO

- Blood's FFI supports `extern service` with `@repr(C)` structs and slices
  (`docs/guide/ffi.md`). Create a small C component/package `esp32s3_bsp`
  compiled by the ESP-IDF toolchain with functions for:
  display (`bsp_display_init`, `bsp_display_flush`, `bsp_backlight`),
  touch (`bsp_touch_read`), I2C bring-up, audio (`bsp_audio_write/read`,
  volume, PA), SD mount/read, battery ADC, RTC, GPIO, delays, logging.
- Those C functions can use ESP-IDF `driver/` and `hal/` first, then direct
  registers where profiling shows call overhead. The C boundary is also where
  `IRAM_ATTR`, DMA-capable allocations and ISR registration live (Blood has no
  section/attribute placement yet).
- **Direct MMIO from Blood** requires volatile loads/stores. Today Blood only
  exposes `std.mem.volatile_zero` / `volatile_zero_slice`. Two options:
  1. Short term: C shim functions per register block (`bsp_gpio_set`, etc.).
  2. Long term (fits "refactor into Blood"): add a compiler intrinsic / syntax
     for volatile pointer read/write and barriers (lowered to LLVM `load
     volatile`/`store volatile`/`fence`), then write drivers as Blood packages
     over `soc/`-derived register offsets; keep only ISR entry/DMA descriptor
     setup in C if attributes are missing.
- Inline assembly: Blood has no inline-asm construct found in `std/`/`docs`;
  don't plan on it until added. Use C shims for special instructions.

## 4. Milestones (suggested order)

Status as of 2026-12-25: M0-M5 landed with the bare-metal target + Espressif
`esp-clang`/`ld.lld` pipeline (staticlib, IR, standalone ELF, linker script,
C ABI, `std.hw`; see `blood/docs/xtensa.md`). M6 is partial: display, touch,
audio, RTC, battery, BOOT input and game/UI run in Blood; Wi-Fi/BLE and TF
storage are not yet used, and standalone ELF does not boot through the ROM
bootloader without a board image/linker script.

| Milestone | Deliverable | Exit check |
|---|---|---|
| M0 | Probe Espressif LLVM/clang for Xtensa on this Mac | `clang --target=... -mcpu=esp32s3 -S -emit-llvm` and `llc -mcpu=esp32s3` produce sane IR/asm with layout `e-m:e-p:32:32-i64:64-i128:128-n32` |
| M1 | Blood emits IR for a trivial package with `--emit ir` | IR has Xtensa triple/layout; Espressif clang compiles it to `.o`; `xtensa-esp32s3-elf-gcc` links it with a minimal IDF component |
| M2 | `esp32s3` target row + freestanding runtime; Blood app links into an IDF project | `app_main` calls exported Blood function; output on USB Serial/JTAG; build/flash via `idf.py` |
| M3 | GPIO + I2C + expander + display bring-up | Backlight PWM and ST77916 init from Blood/C shim; clear screen and partial rectangle via QSPI DMA; read panel reg 0x04 |
| M4 | Touch + RTC + battery ADC | IRQ-driven touch coordinates; PCF85063 time read/write; battery voltage formula checked with meter |
| M5 | Audio + TF card | I2S tone / PCM file playback via ES8311 + PA; mic capture via ES7210; SDMMC 1-bit FATFS |
| M6 | Wi-Fi/BLE + input/UI + power modes | Connect Wi-Fi, scan BLE, deep-sleep wake test, then replace C shim hot paths with Blood registers/drivers |

## 5. Risks and open questions

Status: risks 1-6 were resolved by the bare-metal target + Espressif
`esp-clang`/`ld.lld` route (`blood/docs/xtensa.md`) and `std.hw`; 7 (backup)
is an operator step before flashing; the remaining risks are the
single-threaded fixed-heap runtime, unvalidated float C ABI, untried
Wi-Fi/BLE, TF card and low-power paths, and standalone ELF not booting through
the ROM bootloader by itself. This document covers ESP32-S3 (Xtensa LX7); the
ESP32-C6 (RISC-V) port lives in `chips/esp32c6`.

1. **Is Espressif's Xtensa LLVM backend mature enough for all Blood IR?**
   ESP-IDF ships GCC for Xtensa; LLVM Xtensa is less exercised. Test byval
   structs, 64-bit arithmetic/division, struct returns, atomics, varargs,
   `llvm.memcpy/memset`, trap/unwind, switch lowering and globals early.
2. **ABI/config match with GCC-built IDF libraries**: windowed ABI, code model
   / longcalls, literal sections, stack alignment, FPU calling conventions,
   `_Bool`/narrow-int extension. Differential-test Blood's C ABI against
   Espressif clang; inspect generated calls in assembly.
3. **libLLVM build on macOS arm64**: the fork is patched for Xtensa; building
   `libLLVM` dylib 23 with host targets + Xtensa needs cmake/ninja and may
   need patches. Fallback for M0–M1: use Espressif's prebuilt `clang` binary
   on Blood's `.ll` (external-tool emit path) until libLLVM builds.
4. **Runtime linkage**: which libgcc/compiler-rt helpers are needed; whether
   `xtensa-esp32s3-elf-gcc` linker script / start files conflict with Blood's
   own static archive; avoiding Blood's hosted runtime (`std.sys.Host`,
   POSIX assumptions) in the image.
5. **Memory ownership**: ESP-IDF heap vs Blood freestanding allocator; DMA
   capability flags; PSRAM vs internal SRAM; stack placement for main and
   interrupts.
6. **No volatile/MMIO/inline-asm/section attributes in Blood yet**: direct
   register programming is the eventual goal but needs compiler work; keep the
   C shim small and review it for elimination triggers.
7. **Flashing on V2**: verify partition layout and factory backup before
   flashing experiments; do not overwrite the only known-good image without a
   full 16 MB readback (`esptool read_flash 0 0x1000000 backup.bin`).
8. **Repo rules**: any permanent compiler/std change must pass the finish gate
   (`blood check`, `blood lint`, `blood test`, build for binaries) and the
   review gate from `AGENTS.md`; new compiler files go into the batch list in
   `compiler/package.blood`. This research folder itself is documentation only.
