# QEMU RISC-V Blood demo kit

Shared implementation for the QEMU UART Blood demo entries
(`apps/QemuBloodDemo`, `apps/QemuSifiveUBloodDemo`,
`apps/QemuShaktiCBloodDemo`). It runs the same shared
`blooddemocore` frame/game engine as the ESP32-S3/C6 Blood demos and renders
the 360x360 core canvas as a 40x20 ANSI truecolor half-block terminal image
over the machine UART.

QEMU RISC-V models have no display panel, touch controller, speaker, or audio
codec. The UART terminal is the display and touch is injected over UART:

- `T <x> <y> <down>` press/release in core coordinates (0..359); hold for a
  long press to start Ichor Skimmer.
- `P <x> <y>` one-frame tap.
- `H` help, `X` exit.

Audio synthesis state still runs in the shared core, but no audio is played.

## Build and run (QEMU virt, RV64 or RV32)

```sh
blood build --target riscv64imac apps/QemuBloodDemo -o /tmp/qemu-blooddemo.elf
timeout 20 qemu-system-riscv64 -M virt -bios none -nographic -monitor none -kernel /tmp/qemu-blooddemo.elf
```

For RV32 use `--target riscv32imac` and `qemu-system-riscv32`. For sifive_u use
`apps/QemuSifiveUBloodDemo` with `--target riscv64imac` and
`-M sifive_u -cpu sifive-u54`. For shakti_c use `apps/QemuShaktiCBloodDemo`:

```sh
blood build --target riscv64imac apps/QemuShaktiCBloodDemo -o /tmp/qemu-shakti-blooddemo.elf
timeout 20 qemu-system-riscv64 -M shakti_c -nographic -monitor none \
    -bios /tmp/qemu-shakti-blooddemo.elf
```

QEMU marks shakti_c deprecated. Type `H` or `T 180 150 1` in the terminal.
