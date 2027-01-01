# QEMU shakti_c Blood demo

Thin RV64 entry for `qemudemo.run(.ShaktiC)` using `riscv64imac`, the default
128 MiB linker script, and QEMU
`-M shakti_c -nographic -monitor none -bios <elf>`. Renders the shared Blood
demo in the UART terminal with `T`/`P` touch injection. QEMU marks `shakti_c`
deprecated/unmaintained; see
[`../QemuDemoKit/README.md`](../QemuDemoKit/README.md) for controls and notes.
