# esp32s3 live integration interface

Status: interface_ready (package `esp32s3`, namespace `esp32s3`). Pure Blood,
`caps: []`, no FFI/C/assembly. Depends on `soc`, `runtime`, and `boot`, and on
the `std.hw`/`std.target`/`std.port`/`@section` primitives from the public fork
[jasontally/blood](https://github.com/jasontally/blood), branch
`pureblooded-target` (based on Blood v0.0.29). Host checks use a matching
sealed std store (`BLOOD_STD_STORE=DIR` with a compiler built from that
branch); host tests provide the in-memory `Mock` layer. Verified on ESP32-S3
(Xtensa LX7); the ESP32-C6 (RISC-V) live layers are provided by `chips/esp32c6`.

This package is the single owner of the ESP32-S3 live layers behind the stable
`soc`, `runtime`, and `boot` contracts. It is chip-level (no board/game/RTOS
policy).

## Live layers

| Stable service | Live layer | Needs | Notes |
|---|---|---|---|
| `soc.Mmio` | `esp32s3.Mmio.Live` | none | `std.hw.mmio_read32/write32/fence`; accepts peripheral/MMU/cache registers and internal SRAM/PSRAM/RTC word addresses, including `boot.load_image` `.Load` destinations. |
| `runtime.Cpu` | `esp32s3.Cpu.Live` | none | `std.port` interrupt save/restore, core id, in_isr, cycle count, fence, halt; `std.target.special_read/write(.Threadptr)` for THREADPTR. |
| `runtime.Time` | `esp32s3.Time.Live` | `soc.Mmio` | SYSTIMER unit 0, 64-bit monotonic counter at 16 MHz (62.5 ns/tick, XTAL/2.5, CPU-clock independent). Layer enables the SYSTIMER clock on provide; `now_ns` reads ticks, `sleep_us` busy-polls the counter (bounded to 10M stalled polls, then returns early). |
| `runtime.Console` | `esp32s3.Console.UsbSerialJtag` | `soc.Mmio` | Default device console on the native USB-Serial-JTAG port. Initializes USB device clock, internal PHY, and pads; writes bytes to EP1 TX FIFO and flushes with `WR_DONE`. Bounded wait drops output rather than hanging when no host drains the FIFO. |
| `runtime.Console` | `esp32s3.Console.Uart0` | `soc.Mmio` | UART0 at 115200 8N1 on the 40 MHz XTAL clock. Pin/IO_MUX routing is board-owned (ROM default pins work when the board uses UART0). |
| `runtime.Console` | `esp32s3.Console.Uart0Baud(baud: u32)` | `soc.Mmio` | Same as `Console.Uart0` with a caller-chosen baud; invalid/unachievable baud leaves the console inactive (writes drop). |
| `boot.Flash` | `esp32s3.Flash.Live` | `soc.Mmio` | SPI1 user controller, slow read command `0x03`, 24-bit address, 32-bit MISO, <=20 MHz derived from the MSPI core clock. `read_u32(offset)` returns little-endian words for offsets `< 16 MiB`; out-of-range/timeouts return `0xFFFF_FFFF`. Layer initialization clocks the SPI0/1 block and configures CS0; calling `spi_flash_init` again re-applies the configuration. |
| `boot.BootTarget` | `esp32s3.BootTarget.Live` | `soc.Mmio` | `enter(entry_addr)` prepares a fresh 16-byte aligned internal-RAM stack frame with `std.target.context_prepare` and switches via `std.target.context_switch` (never returns; halts if it does). `recover()` sets `RTC_CNTL_FORCE_DOWNLOAD_BOOT` and triggers a system reset to ROM USB/UART download mode. |

All stateful layers initialize their peripheral once when provided (`let`
step in the layer). Provide the layers at a root `provide` block:

```blood
provide { Mmio.Live, Cpu.Live, Time.Live, Console.UsbSerialJtag, Flash.Live, BootTarget.Live } {
    // boot.boot(...), runtime code, std adapters, ...
}
```

`runtime.Clock.Runtime` and `runtime.Stdio.FromConsole` are provided by the
`runtime` package and stack directly over `Time.Live` and `Console.*`:

```blood
provide { Time.Live, Clock.Runtime } { ... }
provide { Console.UsbSerialJtag, Stdio.FromConsole } { ... }
```

## Interrupt wiring

`runtime.InterruptTable` stays caller-owned. `esp32s3` keeps it in sync with
`std.port` and `soc.interrupt`:

- `irq_attach(mut table, source, priority, handler) -> bool` — registers in the
  table and `std.port.irq_register`; rolls back the table entry if the port
  rejects it.
- `irq_detach(mut table, source) -> bool` — unregisters, disables, and removes
  the port handler.
- `irq_enable(mut table, source) -> bool` / `irq_disable(mut table, source) -> bool`
  — update the table mask and the core's Xtensa interrupt enable register via
  `std.port.irq_enable/disable`.
- `irq_clear_pending(source)` — clears the pending CPU interrupt via
  `std.port.irq_clear_pending`.
- `irq_route(mut table, peripheral_source, cpu_irq, priority, handler) -> bool`
  (needs `soc.Mmio`) — attaches `cpu_irq` and routes a peripheral source
  (`soc.INTR_SOURCE_*`) to it with `soc.intr_route`. It does not enable the CPU
  interrupt; call `irq_enable` after the peripheral is configured.
- `irq_disconnect(peripheral_source)` (needs `soc.Mmio`) — disconnects a source
  with `soc.intr_disconnect`.
- `tick_start(core, hz, handler)`, `tick_stop(core)`, `crosscore_register(handler)`,
  `crosscore_send(core)` — forwarders to `std.port` per-core CCOMPARE tick and
  cross-core yield hooks.

Hardware ISR entry/exit dispatch and context switching belong to the target's
`std.port` runtime ([docs/pureblooded-target.md](https://github.com/jasontally/blood/blob/pureblooded-target/docs/pureblooded-target.md)); handlers passed
to `irq_attach`/`irq_route` must be top-level captureless `fn(u32) -> ()`
values. Use `runtime.CROSSCORE_IRQ` (0), `runtime.TICK_IRQ_CORE0` (6), and
`runtime.TICK_IRQ_CORE1` (15) for reserved CPU interrupts.

## Startup, boot entry, and linker

- `esp32s3.bring_up_default_peripherals()` (needs `soc.Mmio`) enables the
  SYSTIMER, USB-Device, UART0/1/2, and SPI0/1 peripheral clocks/reset releases.
- `esp32s3.map_psram_region(first_index, pages, phys_base)` validates and maps
  PSRAM pages through `runtime.map_psram_region`.
- `esp32s3.probe_machine()` calls `runtime.probe_machine`.
- `esp32s3.configure_cpu_clock_240() -> bool` (needs `soc.Mmio`) brings a
  standalone app up on the 480 MHz BBPLL / 240 MHz CPU clock (40 MHz XTAL,
  default DBias 28, LDO slaves released). The function and its analog-I2C/
  calibration helpers are marked `@section(".iram1.text")`, so the app can
  run it from internal RAM while executing flash XIP (the ESP-IDF bootloader
  does the same); PSRAM cache helpers are IRAM-marked for the same reason. If MSPI/PSRAM already uses the BBPLL
  it reuses that PLL instead of recalibrating it; if the CPU is already on PLL
  it only updates period/divider. Returns false without switching on analog I2C
  or calibration timeout. APB rises from 40 to 80 MHz, so I2C/SPI timing
  generators configured for 40 MHz must be set to `source_hz = 80_000_000`
  after the switch. Ceiling: no eFuse/PVT DBias tuning yet.
- `esp32s3.copy_words(dst, src, words)`, `esp32s3.fill_words(dst, words, value)`,
  `esp32s3.copy_bytes(dst, src, bytes)`, `esp32s3.fill_bytes(dst, bytes, value)`
  (needs `soc.Mmio`): 32-bit word loops unrolled four times; `copy_words`/
  `fill_words` use only aligned 32-bit accesses and are safe for word MMIO
  windows. `copy_bytes`/`fill_bytes` use aligned 32-bit bodies and full-word
  read-modify-write for unaligned ends (or differing src/dst offsets in
  `copy_bytes`), so they are RAM-only and not for FIFO/read-to-clear/write-only
  registers. `copy_words`/`copy_bytes` require non-overlapping ranges.
- `esp32s3.boot_from_flash(flash_size)` calls `boot.boot(boot.PARTITION_TABLE_OFFSET, flash_size)`.
- `esp32s3.bootloader_main()` / `bootloader_entry(flash_size)` is the reference
  second-stage bootloader entry: provides the live layers, brings up default
  peripherals, clears any stale ROM force-download flag, and calls `boot.boot`,
  which loads and enters the best valid app via `BootTarget.enter` or arms ROM
  download recovery via `BootTarget.recover`. It returns 0/1 only if control
  comes back on a non-device build. Use it as a Blood build entry with a board
  bootloader linker layout that keeps the bootloader code/data/stack disjoint
  from the app images' internal-RAM `.Load` destinations.
- `linker/internal_ram.ld` maps executable sections (`.iram1.vectors`,
  `.literal`, `.text`, `.iram1.text`) into IRAM `0x40370000..0x403CB700` and
  `.rodata`/`.tdata`/`.tbss`/`.data`/`.bss` plus the 64 KiB stack into the
  data-accessible DRAM alias `0x3FC88000..0x3FCDB700` (ESP32-S3 has separate
  instruction/data buses; IRAM-only `0x40370000..0x40378000` is not
  data-addressable). A no-load dummy advances the DRAM region past any IRAM code
  that shares physical D/IRAM above `0x40378000`. `__stack_top` is
  `0x3FCDB700`. It is for standalone probe images loaded by ROM through an ESP
  image wrapper (all sections have LMA=VMA, so the startup `.data`/`.tdata` copy
  is a no-op). It is not a safe bootloader layout when app `.Load` segments
  target the same internal RAM. Application flash-mapping linker layouts
  (DROM/IROM segments congruent to their image offsets mod 64 KiB) remain
  board-owned and must satisfy `boot.load_image`'s alignment checks.

### Vector table placement

The target compiler emits the Xtensa exception/interrupt vector table and ISR
entry/restore trampolines as one relocatable, allocatable `.iram1.vectors`
input section (alignment 0x400, size at least 0x400: window overflow/underflow
at 0x000, level 2-5 vectors at 0x180-0x240, debug/NMI/kernel/user/double at
0x280-0x3C0, trampolines at 0x400+). Link it whole at any 0x400-aligned
internal-IRAM address:

```ld
  .iram1.vectors : ALIGN(1024) {
    KEEP(*(.iram1.vectors))
  } > IRAM
```

Do not define `_vector_table` in the linker script: the target runtime exports
global `_vector_table` at offset 0 and the `__blood_xtensa_vector_table` alias,
and weak `_start` installs `VECBASE = _vector_table`. On ESP32-S3 place code and
vectors in IRAM (`0x4037xxxx` IRAM alias) and rodata/data/bss/stack in the
data-accessible DRAM alias (`0x3FC8xxxx`..), never `.rodata`/`.data`/`.bss` at
`0x4037xxxx`. Boot code that jumps to an
application entry without `_start` can call
`__blood_xtensa_vectors_install()`. Treat the section as a normal loaded
section (not NOLOAD); in flash layouts give it IRAM VMA and load/copy it to IRAM
before installing VECBASE or enabling interrupts. Each bootloader and app image
needs its own non-overlapping `.iram1.vectors` in its IRAM region.

`linker/internal_ram.ld` places it first in RAM, before `.text`. Board
bootloader and application linker layouts must include the same 0x400-aligned
placement at the start of their executable IRAM region.

### Boot-path constraint

`Flash.Live` uses the SPI1 user transaction path, which shares the flash bus
with the cache controller. As in ESP-IDF, the second-stage bootloader must run
from internal RAM (or suspend the flash cache) while reading flash, and its
own code/data/stack must not overlap the internal-RAM `.Load` destinations of
the app image it loads (the loader writes those segments through `soc.Mmio`
before `BootTarget.enter`). `bootloader_main` assumes a board bootloader linker
layout that satisfies both; the application entry runs from its loaded image
after `BootTarget.enter`.

### BootTarget.enter note

The published target contract exposes `context_prepare`/`context_switch` but no
raw jump primitive. `enter_application(entry_addr)` builds a start frame at
`DEFAULT_APP_STACK_TOP` (`0x3FCDB700`, the data-addressable DRAM alias top
matching `linker/internal_ram.ld`) with `rfe` semantics (`PS=0x50030`,
interrupts enabled at level 0, `a6=0`), and switches to it.
`enter_application_with_stack` takes a caller-chosen 16-byte aligned
data-addressable DRAM stack top in `0x3FC88000..0x3FD00000` (not the IRAM bus
alias). The entry address must be a valid app entry from a verified image. No
heap allocation occurs on this path.

## Probes and tests

Host tests (`esp32s3/live_tests.blood`) exercise `Time.Live`, the USB-Serial-
JTAG/UART0/custom-baud console layers, `Flash.Live`, startup helpers, the
interrupt-contract constants, and the pure decimal digit, UART/SPI clock
divider, and SYSTIMER tick-conversion helpers against an in-memory MMIO mock
(`Mock`), including simulated SPI flash reads and SYSTIMER snapshots.

On-device probes (`esp32s3/probes.blood`) cover mapped-register MMIO reads,
CPU core/cycles/THREADPTR/critical section, SYSTIMER monotonicity and a 1 ms
delay, SPI flash partition-table magic read, and console output:

- `probe_mmio()`, `probe_cpu()`, `probe_time()`, `probe_flash()` each need their
  respective live service; `run_all()` wires defaults and prints PASS/FAIL lines.
- `probe_main() -> u8` is a buildable entry returning 0 on success, 1 on failure;
  it clears the ROM flash-boot MWDT and RTC watchdogs via
  `disable_watchdogs_direct` (including the RTC flash-boot mode that resets
  cold power-on boots after a few seconds) before other work and waits 2 s for
  a host serial reader to attach. Both boot and
  probe images require the `.iram1.vectors` section above; without it a window
  overflow jumps to an unset vector and hangs until the watchdog resets.

Run on device by building `esp32s3.probe_main` (or a wrapper entry) for
`--target esp32s3`, wrapping the ELF as an ESP image, and flashing with the
factory flash image backed up and ROM download recovery available.

### Handoff from an ESP-IDF bootloader

An existing ESP-IDF 6.1 bootloader at 0x0 refuses an application image at an
app partition offset when segment 0 does not begin with the `esp_app_desc_t`
magic word (`0xABCD5432`, checked when `SOC_MMU_PAGE_SIZE_CONFIGURABLE` is set).
Raw Blood ELF images (single IRAM segment, no IDF app descriptor) therefore do
not boot under the stock IDF bootloader, even though their image header and
checksum/hash are valid. Boot Blood images with the Blood second-stage
bootloader (`bootloader_main`, no descriptor requirement) at 0x0, or have the
board image builder prepend an IDF-compatible descriptor segment.

## App boot artifacts (World Flip / generic boards)

### Linkers

- The target runtime reserves the low IRAM-only 32 KiB `0x40370000..0x40378000`
  as the ICache data array, so executable IRAM code starts at or above
  `0x40378000`. `linker/internal_ram.ld` uses IRAM `0x40378000` length `0x68000`
  and DRAM alias `0x3FC88000` length `0x68000` (end `0x3FCF0000`), 32 KiB stack
  top `0x3FCF0000`, section order `.literal.init`, `.text.init`, `.literal*`,
  `.iram1*`/`.iram1.text*`, `.text*`. `linker/app.ld` follows the disjoint
  bootloader map: app code `0x403A5000..0x403B9000` (`0x3FCB5000..0x3FCC9000`
  physical), 4 KiB internal-DRAM DMA window `0x3FCC9000..0x3FCCA000`
  (`__dma_heap_start`/`__dma_heap_end`, `esp32s3.DMA_WINDOW_BASE`), flash DROM
  `.drom.rodata` at `0x3C000020` (max 448 KiB), and optional IROM `.irom.text`
  at `0x42000020` (max 320 KiB). `linker/bootloader.ld` remains the smaller
  disjoint bootloader layout (`0x40378000..0x403A5000` / `0x3FC88000..0x3FCB5000`,
  16 KiB stack top `0x3FCB5000`) for a separate bootloader image below `0x8000`.

### PSRAM (octal, ESP32-S3R8)

API in `psram.blood` (`needs { soc.Mmio }`):

- `PSRAM_VADDR_BASE = 0x3D00_0000`, `PSRAM_MMU_FIRST_INDEX = 256`,
  `PSRAM_MAX_PAGES = 256`, `PSRAM_DEFAULT_PAGES = 128` (8 MiB).
  DROM flash rodata uses `0x3C000020+`, so PSRAM must use the upper virtual
  window `0x3D000000+`, not `0x3C000000`.
- `psram_vaddr_index(base) -> Option<u64>`, `psram_map_valid(first_index, pages) -> bool`
- `psram_map_at(base, pages) -> u64` maps physical pages 0.. at `base` and
  returns pages mapped (0 invalid); `psram_map_physical(base, phys_base, pages) -> u64`.
- `psram_init_and_map(base, pages) -> bool` runs `psram_octal_init` on a cold
  start (or when no PSRAM mapping exists yet), maps `pages` at `base` (MMU
  physical page base 0), and returns true. A warm call that already has a
  PSRAM mapping skips chip bring-up and only maps the requested pages.
- `psram_has_mapping() -> bool`, `psram_probe_mapped(base) -> bool`.
- All functions in `psram.blood` use `@section(".iram1.text")`: a flash-XIP app
  changes MSPI/cache clocks and suspends ICache while fetching instructions from
  flash, so PSRAM init code must execute from internal RAM.
- `psram_octal_init() -> bool` performs the cold-start sequence: SPI pad mux
  and CS timing, low-speed MSPI setup, OPI DTR MR0 programming, presence check
  and ID read (MR0/MR2/MR4/MR8), fixed 80 MHz DTR phase config (din mode 0,
  zero extra dummy; the ESP-IDF 14-point sweep does not affect SPI1 user-read
  sampling on this path), SPI0 PSRAM cache phase setup, DCache init/reset/enable
  (`ROM_Boot_Cache_Init` register sequence, configured as 64 KiB with a
  64-byte line matching ESP-IDF `DATA_CACHE_64KB`/`DATA_CACHE_LINE_64B`),
  and CS1 enable for cache. Uses
  physical PSRAM page base 0 (not 0x3C000000) in MMU entries.
- A one-word-per-page write/read probe passed on one Waveshare ESP32-S3R8 board
  (`esp32s3.psram_probe_main` at 0x0: `psram_init PASS`, `psram_pages PASS`,
  `psram_probe PASS`, `PROBE PSRAM PASS`). This is a functional probe, not a
timing-margin qualification across temperature or boards.

World Flip uses `runtime.Heap.init(PSRAM_BASE, PSRAM_BYTES)` and
`runtime.Heap.init(DMA_WINDOW_BASE, DMA_WINDOW_BYTES)` with
`PSRAM_BASE = 0x3D00_0000`, `PSRAM_PAGES = 64` (4 MiB) or 128 (8 MiB), and
`DMA_WINDOW_BASE = 0x3FCC9000`, `DMA_WINDOW_BYTES = 0x1000`.

### Image wrapper / build contract

1. Build the Blood app ELF with the compiler from `jasontally/blood` branch
   `pureblooded-target`:
   `blood build --target esp32s3 <pkg>.<entry> --linker-script linker/app.ld -o app.elf`
2. Wrap with esptool (installed on the workstation), which emits the ESP32-S3
   header, segments, XOR checksum and appended SHA-256 and pads flash-mapped
   segments to their 64 KiB MMU alignment:
   `esptool --chip esp32s3 elf2image --flash-mode dio --flash-freq 80m --flash-size 16MB -o app.bin app.elf`
3. Flash the 1 MiB factory app partition at `0x10000`:
   `esptool --port <port> --chip esp32s3 write-flash --flash-mode dio --flash-freq 80m --flash-size 16MB 0x10000 app.bin`
   Assets that do not fit in DROM `.drom.rodata` can be flashed raw after the
   partition (World Flip uses `ASSET_FLASH_OFFSET = 0x200000`) and copied into
   PSRAM using `boot.Flash.read_u32`.

The app image header's entry is `_start` from the ELF; `boot.boot` verifies
the image (partition table, checksum/SHA, mapped segment alignment), loads
`.Load` segments, maps `.Map` segments and `BootTarget.enter` starts it.

## Limits and intentional differences

- `Flash.Live` uses 24-bit flash addresses (`< 16 MiB`) and slow single-line
  reads (<= 20 MHz). This matches the 16 MiB board flash; 32-bit addressing and
  fast/quad modes are future work.
- `Console` writes are polled, not interrupt/DMA driven, and drop bytes on a
  bounded FIFO timeout so a missing host never wedges boot or panic output.
- `Time.Live` assumes the 16 MHz SYSTIMER clock (fixed on ESP32-S3), not CPU
  frequency, so it remains monotonic across CPU clock changes.
- Cross-core yield programming and IRQ entry/exit dispatch are target-owned
  (`std.port`); `esp32s3` forwards to those hooks. `std.port.send_crosscore_yield`
  currently reports false until the target runtime hook lands.
