# QEMU RISC-V DeviceVerify kit

Shared implementation for the QEMU RISC-V DeviceVerify images
(`apps/QemuDeviceVerify`, `apps/QemuSifiveUDeviceVerify`, and the UART-only
`apps/QemuShaktiCDeviceVerify`). It runs the PureBloodedRTOS 1000 Hz tick
check, the pure `net` codec self-tests, and wired Ethernet checks (DHCPv4 lease,
netif apply, gateway ARP, ICMP echo, DNS A query, TCP handshake, and HTTP/1.0
GET to the gateway), then serves a UART command loop:

- `H` help
- `S` status
- `R` rerun pure net codec self-tests
- `N [port]` rerun wired Ethernet checks (default HTTP port 8080)
- `X` exit through the machine finisher (QEMU virt)

QEMU machines have UARTs, no display/touch/audio/Wi-Fi/BLE hardware. Those
checks print `display=0 touch=0 audio=0 mic=0 wifi=0 ble=0` instead of a false
success. `virt` uses legacy virtio-net over virtio-mmio (`force-legacy=true`,
the QEMU default) when `-device virtio-net-device,netdev=net0` is attached;
`sifive_u` uses the built-in Cadence GEM with `-nic user,model=cadence_gem`.
Other QEMU machines have no modelled wired NIC and report `eth nic=0`.

## Build and run (QEMU virt, RV64 or RV32)

```sh
blood build --target riscv64imac --linker-script apps/QemuDeviceVerifyKit/qemu_dma.ld \
    apps/QemuDeviceVerify -o /tmp/qemu-deviceverify.elf
ruby -run -e httpd . -p 8080   # any HTTP server on port 8080 works
timeout 20 qemu-system-riscv64 -M virt -bios none -nographic -monitor none \
    -kernel /tmp/qemu-deviceverify.elf \
    -netdev user,id=net0 -device virtio-net-device,netdev=net0
```

For RV32 use `--target riscv32imac` and `qemu-system-riscv32`.

## Build and run (QEMU sifive_u, RV64)

```sh
blood build --target riscv64imac --linker-script apps/QemuDeviceVerifyKit/qemu_dma.ld \
    apps/QemuSifiveUDeviceVerify -o /tmp/qemu-sifiveu-deviceverify.elf
timeout 20 qemu-system-riscv64 -M sifive_u -bios none -nographic -monitor none \
    -kernel /tmp/qemu-sifiveu-deviceverify.elf -cpu sifive-u54 \
    -nic user,model=cadence_gem
```

Expected wired-network line (host HTTP server listening on port 8080):

```text
eth nic=1 link=1 mac=52:54:00:12:34:56 dhcp=1 ip=10.0.2.15 prefix=24 gw=10.0.2.2 dns=10.0.2.3 lease=86400 netif=1 arp=1 ping=1 dnsq=1 dns_ip=... tcp=1 http=1 tx=... rx=... stage=40
```

`stage` is a progress marker (1 NIC init, 2 link, 3 DHCP, 4 netif, 5 ARP,
6/7 ping/DNS, 8 TCP/HTTP start, 36/37/40 final); the pass/fail results are the
`dhcp`, `netif`, `arp`, `ping`, `dnsq`, `tcp`, and `http` fields. Without a NIC
argument, `eth nic=0 ... stage=1` is printed and the rest of the checks still
run. The `qemu_dma.ld` script reserves 64 KiB at
`0x81000000..0x81010000` so the heap cannot overlap the NIC rings.
