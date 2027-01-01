# QEMU sifive_u DeviceVerify

Thin RV64 entry for `qemudeviceverifykit.run(.SifiveU)` using `riscv64imac`
(`-cpu sifive-u54`) and `--linker-script apps/QemuDeviceVerifyKit/qemu_dma.ld`.
Wired Ethernet uses the built-in Cadence GEM with `-nic user,model=cadence_gem`.
See [`../QemuDeviceVerifyKit/README.md`](../QemuDeviceVerifyKit/README.md) for
the checks, UART commands, and expected output.
