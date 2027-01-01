# QEMU shakti_c DeviceVerify

Thin RV64 entry for `qemudeviceverifykit.run(.ShaktiC)` using `riscv64imac`,
`--linker-script apps/QemuDeviceVerifyKit/qemu_dma.ld`, and QEMU `-bios <elf>`
(the machine boots firmware at `0x80000000` through its ROM reset vector). The
machine has a Shakti UART and no wired NIC or display/touch/audio/radio, so the
wired-network checks report `eth nic=0 stage=1` and hardware checks report
`display=0 touch=0 audio=0 mic=0 wifi=0 ble=0`. Example:

```sh
blood build --target riscv64imac --linker-script apps/QemuDeviceVerifyKit/qemu_dma.ld \
    apps/QemuShaktiCDeviceVerify -o /tmp/qemu-shakti-deviceverify.elf
timeout 20 qemu-system-riscv64 -M shakti_c -nographic -monitor none \
    -bios /tmp/qemu-shakti-deviceverify.elf
```

See [`../QemuDeviceVerifyKit/README.md`](../QemuDeviceVerifyKit/README.md) for
the checks, UART commands, and expected output.
