# runtime interface

Status: interface_ready (package `runtime`, namespace `runtime`). Pure Blood,
`caps: []`, no FFI, no heap in startup/panic paths, no drivers/bootloader/RTOS
kernel/board code.

The package compiles and tests with the pinned stable compiler (0.0.26). Its
hardware-facing operations live behind small Blood services (`Cpu`, `Time`,
`Console`, `Memory`) and a caller-owned `InterruptTable`, plus `soc.Mmio` for
the heap and startup register helpers. `Memory` is the zero-FFI path for fixed
framebuffer/PSRAM/DMA regions: it returns `std.mem.OwnedMemory` handles whose
slices are checked against a root-owned `std.mem.MemoryMap`, with no FFI or
`std.Unsafe` in callers. A device integration supplies the live layers for the
services and `soc.Mmio` using the compiler from
[jasontally/blood](https://github.com/jasontally/blood), branch
`pureblooded-target` (see [Live integration contracts](#live-integration-contracts)).

## `runtime/platform.blood` — CPU seam

```blood
pub service Cpu {
    fn interrupt_save() -> u32;
    fn interrupt_restore(state: u32);
    fn core_id() -> u32;
    fn in_isr() -> bool;
    fn cycle_count() -> u32;
    fn thread_ptr() -> u32;
    fn set_thread_ptr(value: u32);
    fn fence();
    fn halt();
}
```

Constants: `CORE_COUNT` (2), `PRO_CORE` (0), `APP_CORE` (1).
Helpers: `core_valid`, `core`, `critical_enter`, `critical_exit`, `in_isr`,
`cycles`, `thread_ptr`, `set_thread_ptr`, `fence`, `halt`, and
`without_interrupts<R>(body: () -> R) -> R` (masks on entry, restores on every
structured exit).

`Cpu` is per-context and not `shareable`; ISR and cross-core paths use target
primitives or pinned state directly. The live `Cpu` layer maps these to
`std.target`/`std.port` primitives
(`irq_save`/`irq_restore`, `core_id`, `in_isr`, `cycle_count`, `special_read`/
`special_write` for `Threadptr`, `fence`, `halt`). Host tests provide a mock.

## `runtime/thread.blood` — thread identity

`ThreadId { core, thread_ptr }`, `current_thread()`, `install_thread_pointer`,
`on_core(core)` need `{ Cpu }`. Atomics and emulated TLS live in `std.sync`
and the compiler runtime; runtime exposes the target THREADPTR/core identity for
per-thread/per-core state.

## `runtime/time.blood` — time and clock adapter

```blood
pub shareable service Time {
    fn now_ns() -> u64;
    fn sleep_us(us: u64);
}
```

Pure helpers: `ticks_to_ns(ticks, hz)`, `ns_to_ticks(ns, hz)`,
`us_to_ns`, `mhz_to_hz`, `cycle_delta(old, new)`, `cycles_to_ns(delta, mhz)`.
Effectful helpers: `delay_us(us)`, `delay_ms(ms)`, `now_ns()` need `{ Time }`.

`pub layer Clock.Runtime: std.sys.Clock needs { Time }` adapts the standard
clock service: `now` reads `Time.now_ns`; `wall` maps monotonic since-boot ns
onto the timestamp axis (clamped to `i64`; not UTC); `sleep` converts positive
`Duration` to microseconds and calls `Time.sleep_us`; `zone_offset` fails
`IoError(Invalid, "")` because a bare-metal image has no timezone database.
Provide it as `provide { Time.<Device>, Clock.Runtime } { ... }`.

## `runtime/heap.blood` — fixed-region heap

Allocation functions need `{ soc.Mmio }` and operate on 32-bit volatile accesses
over `[base, base + size)`. Regions must be 16-byte aligned, at least one minimum
block, and end at or below `0xFFFF_FFFF`.

```blood
pub struct Heap { ... }
pub struct HeapStats { total_bytes, used_bytes, free_bytes, blocks, free_blocks }

pub fn Heap.init(base: u64, size: u64) -> Option<Heap> needs { soc.Mmio }
pub fn Heap.alloc(mut h: Heap, bytes: u64, align: u64) -> Option<u64> needs { soc.Mmio }
    requires bytes > 0 && heap_align_valid(align)
pub fn Heap.free(mut h: Heap, ptr: u64) -> bool needs { soc.Mmio }
pub fn Heap.stats(h: Heap) -> HeapStats needs { soc.Mmio }
pub fn Heap.check(h: Heap) -> bool needs { soc.Mmio }
```

Also `Heap.base`, `Heap.size`, `Heap.end`, and pure `align_up`,
`heap_align_valid` (`1,2,4,8,16`).

Layout: 16-byte header per block (size, next-free address, magic, flags) followed
by a 16-byte aligned payload. `Heap` is single-owner (not `Copy`). Every payload
is 16-byte aligned, so `align` (1..=16) is accepted for caller intent and is
always satisfied. `alloc` is first-fit with splitting (minimum block 32 bytes)
and rejects corrupt/used free-list entries with a bounded walk; `free` validates the whole physical
chain and confirms `ptr` is a live block start before changing anything, then
rebuilds the free list merging adjacent free blocks. `check` validates the
physical chain and that the free list reaches every free block exactly once.
`stats` reports payload bytes for `used_bytes`/`free_bytes` (block-header
overhead is excluded from both); `total_bytes` is the region size. `stats`
stops at a corrupt block, so its result is only meaningful after `Heap.check`
returns true. Intended for
DMA/platform buffers whose address is shared with hardware; ordinary Blood
values use the compiler heap.

## `runtime/memory.blood` — validated fixed memory

```blood
pub shareable service Memory {
    fn open(addr: u64, bytes: u64, align: u64) -> Option<std.mem.OwnedMemory>;
    fn contains(addr: u64, bytes: u64, align: u64) -> bool;
}
pub layer Memory.Live: Memory needs { std.mem.AddressedMemory }
```

A root builds a `std.mem.MemoryMap` from owned heap regions and linker
reservations, provides `std.mem.AddressedMemory.Regions(map)` and
`Memory.Live`, then calls `Memory.open(addr, bytes, align)` to obtain a
non-forgeable `std.mem.OwnedMemory` handle. `OwnedMemory.u8_slice`,
`i32_slice` and `u32_slice` borrow the handle (`from { m }`), so slice
lifetimes are checked by the compiler. `open` validates the address, size,
and requested alignment against the root map; `i32_slice`/`u32_slice` also
require a 4-byte aligned base and size. No FFI or `std.Unsafe` is needed in
callers.

## `runtime/console.blood` — output seam and std adapter

```blood
pub shareable service Console {
    fn write(text: str);
    fn write_line(text: str);
    fn write_u64(value: u64);
}
```

`pub layer Stdio.FromConsole: std.sys.Stdio needs { Console }` provides standard
output and stderr through `Console.write` (each call must hold whole UTF-8
characters; non-UTF-8 bytes become `"<binary output>"`), `eprintln` through
`Console.write_line`, `is_tty` false, and `read_in` failing
`IoError(Invalid, "<stdin>")`. Both stdout and stderr share `Console`. Provide it as
`provide { Console.<Device>, Stdio.FromConsole } { ... }`.

A reverse `Console`-over-`std.sys.Stdio` adapter is intentionally absent so the
package keeps `caps: []`; host/test code can provide its own `Console` layer.

## `runtime/panic.blood`

`PanicKind` (`Fatal`, `Trap`, `Assertion`, `OutOfMemory`, `Uninitialized`,
`UnexpectedReturn`), `PanicKind.name`, and `format_panic(kind, core, message)`
producing `PANIC [<Kind>] core <n>: <message>`.
`panic_message(kind, message)` needs `{ Console, Cpu }`: streams the panic line
to `Console` using static text, `kind.name()`, and `Console.write_u64` (no
compiler-heap allocation), then calls `Cpu.halt()` (never returns on hardware).
Helpers: `panic(message)`, `panic_oom(bytes)`, `trap(message)`,
`assertion_failed(message)`. `format_panic` returns the same text as a `str` via
interpolation for logs/tests; it may allocate and is not used by the panic path.

## `runtime/interrupts.blood`

Constants: `CPU_IRQ_COUNT` (32), `CROSSCORE_IRQ` (0; FROM_CPU sources
79/80 routed to CPU interrupt 0), `TICK_IRQ_CORE0` (6; Xtensa
`XCHAL_TIMER0_INTERRUPT`), `TICK_IRQ_CORE1` (15; Xtensa
`XCHAL_TIMER1_INTERRUPT`), helper `irq_valid`.

`pub struct InterruptTable` is caller-owned state (no global table; pin it with
the target root if the integration needs ISR access):

```blood
pub fn InterruptTable.new() -> InterruptTable
pub fn InterruptTable.register(mut t, source: u32, handler: fn(u32) -> ()) -> bool
pub fn InterruptTable.unregister(mut t, source: u32) -> bool
pub fn InterruptTable.is_registered(t, source: u32) -> bool
pub fn InterruptTable.enable(mut t, source: u32) -> bool
pub fn InterruptTable.disable(mut t, source: u32) -> bool
pub fn InterruptTable.is_enabled(t, source: u32) -> bool
pub fn InterruptTable.enabled_mask(t) -> u32
pub fn InterruptTable.dispatch(t, source: u32) -> bool
```

`dispatch` runs the handler only when `source` is valid, enabled, and registered;
it returns whether a handler ran. The table has no hardware side effects; the
live integration synchronizes enable/disable/pending-clear with `std.port` and
`soc.interrupt`. `TICK_IRQ_CORE0`/`CORE1` (6/15) and `CROSSCORE_IRQ` (0) match
`std.port.tick_timer_start` and the target ISR/vector layout.

## `runtime/startup.blood`

`ResetCause` (`from_raw(u8)`) covers all `soc.clock.RESET_CAUSE_*` values with
`Unknown { raw }`. `MachineInfo` carries PRO/APP reset causes, CPU clock source,
PLL frequency, pre-divider, cache enables, and mapped PSRAM page/byte counts.

- `probe_machine() -> MachineInfo needs { soc.Mmio }`
- `mapped_psram() -> (pages, bytes) needs { soc.Mmio }` counts valid `.Psram`
  entries in the 512-entry MMU table.
- `psram_region_valid(first_index, pages, phys_base) -> bool` validates MMU
  index/count and the external-RAM window.
- `map_psram_region(first_index, pages, phys_base) -> u64 needs { soc.Mmio }`
  requires `psram_region_valid` and maps consecutive 64 KiB pages as `.Psram`.
- `enable_peripherals(periphs: [soc.Periph]) -> u64 needs { soc.Mmio }` enables
  the module clock and releases reset for each entry.
- `reset_system() needs { soc.Mmio }`.

## Live integration contracts

The installed stable compiler lacks `std.hw`, `std.target`, and `std.port`, so
this package does not embed a live hardware layer while it must pass stable
`blood check`. The live layers are owned by the separate
[PureBloodedESP32S3](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32s3) package
(namespace `esp32s3`), not by runtime:

1. **`soc.Mmio`** (`fn read32(u64) -> u32`, `fn write32(u64, u32)`, `fn fence()`):
   volatile 32-bit accesses via `std.hw.mmio_read32`/`mmio_write32` and
   `mmio_fence`. It must accept peripheral/MMU/cache registers **and** internal
   SRAM/PSRAM word addresses, including image load addresses written by
   `boot.load_image` through `soc.reg_write32`.
2. **`runtime.Cpu`** over `std.port`/`std.target` (see the `Cpu` signatures).
3. **`runtime.Time`** over the tick/cycle timer; `now_ns` monotonic and
   `sleep_us` blocking (busy wait or timer).
4. **`runtime.Console`** over UART/USB-Serial-JTAG output.
5. **Interrupt wiring**: pin the `InterruptTable`, sync enable/disable/clear and
   ISR exit dispatch with `std.port` and `soc.interrupt`.

`boot.Flash` and `boot.BootTarget` are boot-owned integration services, not
runtime services; runtime does not provide flash or boot entry/recovery layers.
`boot.startup` cache/clock configuration uses `soc.Mmio` and is compatible with
the startup helpers here.

## Intentional differences from ESP-IDF

- APIs are Blood services/structs, not C functions or global symbol tables.
- The heap is a caller-owned region allocator over `soc.Mmio` (DMA-addressable
  use), not `malloc`/`heap_caps`; the compiler provides its own heap for Blood
  values.
- `std.sys.Clock.wall` has no RTC epoch on the `Time` seam, and `zone_offset`
  reports `Invalid` rather than reading TZ data.
- Interrupt handlers are registered in a caller-owned table; there is no
  implicit global registry or interrupt allocator.
