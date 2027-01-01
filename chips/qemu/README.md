# QEMU RISC-V support (`qemu`)

Pure-Blood live bindings and drivers for the QEMU RISC-V machines supported by
the compiler `std.port` machine table:

- `qemu.Mmio.Live`: `soc.Mmio` over `std.hw`.
- `qemu.Uart` / `qemu.Console.Uart`: NS16550 (byte and 4-byte stride), SiFive
  UART, OpenTitan ibex-uart, Shakti UART (`0x00011300`), and spike HTIF output;
  RX is available on the MMIO UARTs and is output-only on spike.
- `qemu.Time.Live`: `runtime.Time` over the selected machine timer
  (`std.port.qemu_time_now` / `qemu_time_hz`).
- `qemu.Random.Seeded`: SplitMix64 bytes seeded by the machine timer and a call
  counter. Not cryptographic; QEMU verification only.
- `qemu.Ethernet(dma_base)`: `net.Nic` for QEMU `virt` (legacy virtio-net over
  virtio-mmio, RV64/RV32) and `sifive_u` (Cadence GEM, RV64). The caller must
  reserve a 4096-byte-aligned 0x10000-byte DMA window in its linker script, for
  example `apps/QemuDeviceVerifyKit/qemu_dma.ld` (base `0x81000000`).

QEMU RISC-V machines expose UARTs and, on `virt` with an attached
`virtio-net-device` and on `sifive_u`'s built-in GEM, wired Ethernet. They do
not model a display panel, touch controller, audio codec, Wi-Fi radio, or BLE
radio; device-verification images report those as unsupported.
