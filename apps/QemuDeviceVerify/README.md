# QEMU virt DeviceVerify

Thin RV64/RV32 entry for `qemudeviceverifykit.run(.QemuVirt)`. Requires
`--linker-script apps/QemuDeviceVerifyKit/qemu_dma.ld`; wired Ethernet uses
virtio-net over legacy virtio-mmio when attached with
`-netdev user,id=net0 -device virtio-net-device,netdev=net0`. See
[`../QemuDeviceVerifyKit/README.md`](../QemuDeviceVerifyKit/README.md) for the
full checks, UART commands, and expected output.
