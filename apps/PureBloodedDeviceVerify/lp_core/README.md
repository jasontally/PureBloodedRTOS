# LP core self-test program

Tiny Blood program linked at ESP32-C6 LP SRAM `0x5000_0000`. It writes magic
`0xC6C0B007` to `0x50003F00` and increments the shared counter at `0x50003F04`.
The verification image loads its flat binary into LP SRAM, starts the LP core
through PMU, and checks the marker/counter.

Build (from this directory) and regenerate `../lp_core_image.blood`:

```sh
blood build --target riscv32imac --linker-script lp_core.ld -o /tmp/lp_core.elf
llvm-objcopy -O binary /tmp/lp_core.elf /tmp/lp_core.bin
```

The generated image is an array of little-endian 32-bit words (668 bytes).
