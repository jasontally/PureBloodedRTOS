# soc interface

Status: interface_ready (package `soc`, namespace `soc`). Pure Blood, `caps: []`,
no FFI, no heap/RTOS/board code.

The package has two layers of contract:

1. **A hardware access seam, `soc.Mmio`** (`shareable service` with
   `fn read32(u64) -> u32`, `fn write32(u64, u32)`, `fn fence()`). All register
   operations take `needs { Mmio }`; shareable layers (runtime Time/Console)
   can hold it, using `fence`/`reg_fence` where ordering matters. Host tests
   provide an in-memory `Mmio` layer (the
   package's `soc_tests.blood` has a private register-file layer; other
   packages can provide their own 4-op mock).
2. **Pure register/address logic** that is independent of `Mmio` and host-tested.

## Live MMIO layer requirement

The released compiler 0.0.26 has no `std.hw` and refuses `@intrinsic` outside
`std`/`compiler`. Therefore `soc` does not embed a live device layer. The
`esp32s3` integration package in
[PureBloodedESP32S3](https://github.com/jasontally/PureBloodedRTOS/tree/main/chips/esp32s3) supplies
the live `soc.Mmio` layer using the target's volatile load/store and barrier
primitives (the compiler from [jasontally/blood](https://github.com/jasontally/blood)
branch `pureblooded-target`, based on Blood v0.0.26, exposes
`std.hw.mmio_read32`, `std.hw.mmio_write32`, and `std.hw.mmio_fence`; these are
not in the released compiler). Until that live layer is provided, host checks
and tests exercise the register model through a mock `Mmio`.

`Mmio` is the only seam that needs volatile access; every other soc module
depends on it.

## Modules and public API

### `soc` memory map (`memmap.blood`)
- CPU ids `PRO_CPU`, `APP_CPU`.
- Region constants: `DROM_*`, `IROM_*`, `IROM_MASK_*`, `IRAM_*`, `DRAM_*`,
  `DIRAM_DRAM_*`, `DIRAM_IRAM_*`, `I_D_OFFSET`, `RTC_DATA_*`, `RTC_IRAM_*`,
  `RTC_DRAM_*`, `EXTRAM_DATA_*`, `DMA_*`, `DMA_EXT_*`, `PERIPHERAL_*`.
- Peripheral base constants (`UART*_BASE`, `SPI*_BASE`, `GPIO_BASE`,
  `IO_MUX_BASE`, `RTC_CNTL_BASE`, `SYSTEM_BASE`, `INTERRUPT_BASE`,
  `EXTMEM_BASE`, `MMU_TABLE_BASE`, `SYSCON_BASE`, etc.).
- Predicates `is_drom`, `is_irom`, `is_flash_mapped`, `is_iram`, `is_dram`,
  `is_internal_ram`, `is_rtc_ram`, `is_extram`, `is_peripheral`,
  `is_dma_capable`; checked aliases `dram_to_iram`/`iram_to_dram` returning
  `Option<u64>`.

### `soc.Mmio` and register helpers (`mmio.blood`)
- Service `Mmio` (only production definition here; no heap/state).
- Helpers (all need `Mmio` unless noted): `reg_read32`, `reg_write32`,
  `reg_fence`, `reg_set_bits`, `reg_clear_bits`, `reg_update_bits`,
  `reg_wait_mask(addr, mask, want_set, max_reads) -> bool`.
- `Field { shift, width }` with `mask` (pure), `get`/`put` (pure), `read`/
  `write` (need `Mmio`). Validation is runtime contracts:
  `width in 1..=32`, `shift + width <= 32`.

### Clock and reset (`clock.blood`)
- SYSTEM register addresses and `Field` constants for CPU clock/divider.
- `CpuClkSrc` (`Xtal`, `Pll`, `RcFast`), `CpuPllFreq` (`Mhz80`, `Mhz160`,
  `Mhz240`), with pure conversions `raw`/`period_sel`/`mhz` and
  `cpu_clk_src_from_raw`/`cpu_pll_freq_from_raw`.
- `Periph` enum covering all SYSTEM peripheral clock/reset bits; `bank`, `bit`.
- `periph_clk_enable/disable/enabled`, `periph_reset_assert/release/pulse`.
- `cpu_clock_source`/`set_cpu_clock_source`, `cpu_pre_divider`/
  `set_cpu_pre_divider`, `cpu_pll_freq`/`set_cpu_pll_freq`.
- `reset_system`, `reset_cpu(core)`, `reset_cause(core)`, and
  `RESET_CAUSE_*` constants. `RESET_CAUSE_POWER_ON` (`0x01`) covers both
  chip power-on and chip brown-out, matching ESP-IDF `reset_reasons.h`;
  `RESET_CAUSE_SYS_BROWN_OUT` is `0x0F`. Raw mux/reset writes only;
  clock-tree and PLL/XTAL sequencing stay in boot/runtime.

### Cache, PSRAM and MMU (`cache.blood`)
- EXTMEM register addresses, cache fields and sync bits.
- `CacheKind` (`Instruction`, `Data`), `CacheSync` (`Invalidate`, `Writeback`,
  `Clean`), `MmuTarget` (`Flash`, `Psram`).
- `cache_enable`, `cache_is_enabled`, `cache_set_size_mode`,
  `cache_set_block_size_mode`, `cache_set_icache_way_mode`.
- `cache_sync_start`, `cache_sync_wait`, `cache_sync`; `cache_sync_busy`.
- MMU geometry: `MMU_ENTRY_COUNT` (512), `MMU_PAGE_SIZE` (64 KiB),
  `MMU_ENTRY_INVALID`, `MMU_ENTRY_TYPE_BIT`, `MMU_DBUS_VADDR_BASE`/
  `MMU_IBUS_VADDR_BASE`; pure `mmu_entry_addr`, `mmu_encode`,
  `mmu_decode_page_addr`, `mmu_entry_valid`, `mmu_entry_target`; effectful
  `mmu_map`, `mmu_unmap`, `mmu_read`. PSRAM pages use `mmu_map(..., .Psram)`.

### Interrupt controller (`interrupt.blood`)
- `INTR_SOURCE_COUNT` (99), `CPU_INTR_INVALID` (6), `CPU_INTR_COUNT` (32),
  status/trigger register addresses, and `INTR_SOURCE_*` constants for all
  0..98 sources.
- `intr_map_addr`, `intr_status_addr`, pure `cpu_intr_trigger_addr`.
- `intr_route(source, cpu_intr)`, `intr_disconnect(source)`,
  `intr_route_of(source)`, `intr_is_pending(source)`, `intr_status(word)`,
  `cpu_intr_trigger(index, on)`.
- CPU-level masking/vectors/entry belong to target/runtime.

### GPIO matrix fundamentals (`gpio.blood`)
- `GPIO_PIN_COUNT` (49), `GPIO_MATRIX_*`, `SIG_GPIO_OUT_IDX`, GPIO/IO_MUX
  register addresses and `Field` constants.
- `GpioIntr` trigger enum + `raw`; `OenSource` (`Peripheral`/`GpioRegister`).
- Pure helpers: `gpio_pin_valid` (rejects 22..25), `io_mux_addr`,
  `gpio_pin_reg`, `gpio_matrix_in_addr`, `gpio_matrix_out_addr`,
  `gpio_pin_bit`, `gpio_pin_mask`, `gpio_drive_bits` (swaps low bits on
  GPIO17/18), `gpio_matrix_in_value`.
- Pad: `gpio_pad_select_gpio`, `gpio_set_input_enable`,
  `gpio_set_pullup`, `gpio_set_pulldown`, `gpio_set_filter_enable`,
  `gpio_set_drive_strength`.
- GPIO: `gpio_set_output_enable`, `gpio_set_open_drain`, `gpio_set_level`,
  `gpio_get_level`, `gpio_set_intr_type`, `gpio_intr_enable`,
  `gpio_intr_status_low/high`, `gpio_intr_clear_low/high`,
  `gpio_intr_clear`.
- Matrix: `gpio_matrix_out_select`, `gpio_matrix_out_set_invert`,
  `gpio_matrix_out_set_oen`, `gpio_matrix_out_connect_gpio` (signal
  `SIG_GPIO_OUT_IDX`, output-enable from `GPIO_ENABLE_REG`, no inversion),
  `gpio_matrix_in_connect`, `gpio_matrix_in_connect_const`,
  `gpio_matrix_in_bypass`.

## Contracts and limits
- Pin and source indices use runtime `requires` contracts (`gpio_pin_valid`,
  `source < 99`, `cpu_intr < 32`, `index < 512`, etc.); invalid inputs trap.
- `soc` does not allocate, schedule, dispatch interrupts, configure clocks
  beyond raw mux/reset bits, or provide drivers.
