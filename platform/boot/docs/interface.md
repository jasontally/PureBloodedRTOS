# boot interface

Status: interface_ready (package `boot`, namespace `boot`). Pure Blood, `caps: []`,
no FFI, no heap allocation in production paths. Depends only on `soc` and Blood
`std` core (`std.crypto.Sha256`, `std.hash.crc32`). No runtime, drivers, RTOS,
board, or game code.

## Services

### `boot.Flash`

```blood
pub service Flash {
    fn read_u32(offset: u64) -> u32;
}
```

Word-addressable byte-offset view of the main flash device. Reads one
little-endian 32-bit word at a byte offset that is a multiple of four. The
ESP32-S3 integration supplies the live layer over the SPI flash controller;
host tests supply an in-memory layer. Out-of-range reads are the layer's
responsibility; boot code bounds-checks all offsets against the partition or
flash size it is given.

### `boot.BootTarget`

```blood
pub service BootTarget {
    fn enter(entry_addr: u32) -> ();
    fn recover() -> ();
}
```

Control transfer and recovery entries supplied by the platform integration
(`runtime`/target live layer). `enter` transfers control to a verified
application entry address and does not return on hardware; `recover` runs the
download/UART recovery path when no valid image can be booted. Host tests
provide a recording layer. The published target contract has no raw jump
primitive, so the live transfer stays behind this service instead of baking a
target shim into `boot`.

## Module contracts

### `boot/flash.blood`

- `Flash` service only.

### `boot/bytes.blood`

- `u16_at([u8], u64) -> u16`, `u32_at([u8], u64) -> u32`
- `put_u16_at(mut [u8], u64, u16)`, `put_u32_at(mut [u8], u64, u32)`
- Little-endian helpers with `requires` bounds contracts.

### `boot/partition.blood`

ESP-IDF-compatible partition table format (`esp_partition_info_t`): 32-byte
entries, magic `0x50AA`, optional MD5 record magic `0xEBEB` (digest at byte
16), end record magic `0xFFFF`/type `0xFF`/subtype `0xFF`.

- Constants: `PARTITION_TABLE_OFFSET` (`0x8000`), `PARTITION_TABLE_MAX_LEN`
  (`0xC00`), entry/type/subtype/flag constants matching `esp_flash_partitions.h`.
- `Partition { type_id, subtype, offset, size, label: [u8; 16], flags }` with
  `is_app`, `is_factory_app`, `is_ota_app`, `is_ota_data`.
- `parse_partition_entry`, `encode_partition_entry`, `partition_label_matches`.
- `read_partition_entry`, `read_entry_magic`, `read_partition` (`needs Flash`).
- `verify_partition_table(table_offset, flash_size) -> u64 fails { PartitionError }`:
  verifies the table window fits in `flash_size`
  (`table_offset + PARTITION_TABLE_MAX_LEN`), record magics, partition bounds
  against `flash_size`, 4 KiB offset/size alignment and non-zero size,
  pairwise non-overlap, optional MD5 digest (streaming MD5, no allocation),
  and the terminating record (magic `0xFFFF`, type/subtype `0xFF`); returns
  partition count excluding the MD5 record.
- `find_partition(table_offset, type_id, subtype) -> Option<Partition>` and
  `find_partition_by_label(table_offset, label) -> Option<Partition>`.

### `boot/md5.blood`

- Private streaming RFC 1321 MD5 core used by partition table verification so
  boot paths allocate no heap. Known-answer tests cover empty, `"abc"`, and
  `"message digest"` vectors.

### `boot/image.blood`

ESP32-S3 image header (24 bytes, `esp_image_header_t`), segment headers (8
bytes), XOR checksum in the last byte of the 16-byte-aligned block after the
segments, and optional appended 32-byte SHA-256 over everything before it
(`hash_appended`).

- `parse_image_header`, `parse_image_segment`, `read_image_header`.
- `segment_action(load_addr) -> SegmentAction`:
  - `.Map` for `DROM`/`IROM` window addresses (flash cache-mapped),
  - `.Load` for internal `DRAM`/`IRAM` and RTC RAM,
  - `.Ignore` for reserved low addresses (`< 0x1000_0000`),
  - `.Invalid` otherwise.
- `entry_addr_valid(entry_addr)`: `IROM`, `IRAM`, or RTC IRAM.
- `verify_image(image_offset, partition_size) -> ImageMetadata fails { ImageError }`:
  validates magic, segment count (`<= 16`), SPI mode/speed/size nibble, chip id
  `0x0009`, entry address, segment alignment/bounds/load-address class, that
  `.Load` segments stay within one internal or RTC RAM window, that `.Map`
  segments have matching page offset with `MMU_PAGE_SIZE` and stay in one
  flash window, checksum, and appended SHA-256 when `hash_appended` is set.
- `ImageMetadata { header, image_len, checksum_offset, checksum }`.
- `load_image(image_offset, partition_size) -> ImageMetadata needs { Flash, soc.Mmio } fails { ImageError }`:
  runs `verify_image` first, then copies `.Load` segments word-by-word with
  `soc.reg_write32` and maps `.Map` segments with `soc.mmu_map(..., .Flash)`.
  Verification completes before any RAM write, so verification failures leave
  memory untouched. A post-verification map failure (unreachable for an image
  that passed `verify_image`) can leave earlier writes/mappings in place. Caches
  must be enabled before entering the image.

### `boot/ota.blood`

OTA data select entries (`esp_ota_select_entry_t`, 32 bytes at offsets 0 and
`0x1000` in the OTA data partition): `ota_seq`, `ota_state`, and IEEE CRC-32 of
the four little-endian `ota_seq` bytes.

- `parse_ota_select_entry`, `read_ota_select_entry`, `ota_select_crc`,
  `ota_select_valid`, `active_ota_seq(ota_data_offset) -> Option<u32>`,
  `ota_seq_to_slot(seq, app_count) -> Option<u64>`.
- Invalid CRC, `ota_seq == 0xFFFF_FFFF`, and states `INVALID`/`ABORTED` are not
  selectable; the higher valid sequence wins. OTA selection only accepts slot
  indices `0..15` (subtypes `0x10..0x1F`); a slot index `>= 16` is skipped so it
  cannot alias `PART_SUBTYPE_APP_TEST` (`0x20`).

### `boot/startup.blood`

- `CacheConfig { data_large, instruction_large, data_block_mode, instruction_block_mode }`.
- `configure_caches(CacheConfig) needs { soc.Mmio }`: disables both caches,
  writes size/block modes, re-enables both.
- `enable_default_caches() needs { soc.Mmio }`: reset-default sizes/modes.
- `configure_cpu_clock(src, pll, divider) needs { soc.Mmio }`: programs
  divider, PLL selection, then source mux in that order.

### `boot/boot.blood`

- `BootOutcome { Booted { entry_addr, partition_offset }, Recovery }`.
- `boot(partition_table_offset, flash_size) -> BootOutcome needs { Flash, soc.Mmio, BootTarget }`:
  1. `verify_partition_table`; failure -> `BootTarget.recover()`.
  2. OTA-selected slot from OTA data partition (when valid and present).
  3. Factory app.
  4. Every remaining app partition in table order.
  Each candidate is loaded through `load_image`; on success calls
  `BootTarget.enter(entry_addr)`. If none verifies, calls
  `BootTarget.recover()` and returns `.Recovery`.

## Integration requirements

- Live `soc.Mmio` layer: used for cache/clock/MMU registers and for loading
  `.Load` segments into internal/RTC RAM via `soc.reg_write32`, so it must
  support word writes to SRAM load addresses as well as peripheral registers.
  It must not heap-allocate on these paths.
- Live `boot.Flash` layer: reads raw flash words at byte offsets, including
  the partition table at `0x8000` and app images at partition offsets. It must
  not heap-allocate on these paths.
- Live `boot.BootTarget` layer: `enter`/`recover` must not heap-allocate before
  transferring control.
- Caches/MMU: caller runs `boot.startup.configure_caches` (or equivalent) and
  cache maintenance after MMU mapping before `BootTarget.enter`.
- Secure boot signatures, flash encryption, anti-rollback eFuse checks, and
  the live SPI flash controller itself are out of scope for this package and
  remain integration/future work.

## Verification

Host: `blood check boot/`, `blood lint boot/`, `blood test boot/` with the
pinned 0.0.26 compiler. Tests cover partition table parse/encode/MD5/bounds/
alignment/overlap/terminator, image headers/segments/checksum/SHA-256/load/map/
MMU entries/RAM-window bounds, OTA selection and CRC (including 17-entry slot
guard), cache/clock startup, multi-segment loading, zero-heap-allocation
budget (`@budget(max_heap_allocs: 0)`) on image, partition-verification, and
boot paths, and boot priority/fallback/recovery paths.
