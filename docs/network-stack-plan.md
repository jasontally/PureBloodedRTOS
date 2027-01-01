# Pure-Blood networking stack plan (lwIP / ESP-NETIF as guides)

Goal: one pure-Blood TCP/IP stack and netif layer that serves Wi-Fi, wired
Ethernet, loopback, and other NICs (including offloading NICs) and exposes the
existing `std.sys.Net` socket seam so `pkg/http` and `pkg/tls` run on device
with no per-app changes. IPv6 is a first-class network layer (not a later
bolt-on): IPv6 headers/extension headers, ICMPv6, NDP, SLAAC/DHCPv6, and
IPv6-capable UDP/TCP sockets ship alongside IPv4. Thread (IEEE 802.15.4
6LoWPAN mesh) is a required later NIC/service target and depends on this IPv6
core: 6LoWPAN header compression, mesh addressing, fragment reassembly, MLE,
and Thread network data/commissioning sit above the chip IEEE 802.15.4 radio.
No C/assembly/FFI; use lwIP, OpenThread, and ESP-NETIF only as design guides,
not as linked code or copied APIs.

## Ownership

- New workspace member `net` in `/Users/jtally/blood/PureBloodedRTOS/platform`
  (`members: ["soc", "runtime", "drivers", "boot", "net"]`). It owns the
  protocol core, `net.nic`/`net.netif`/`net.wifi` services, and the device
  `std.sys.Net`/`std.sys.Poll`/`std.sys.Random` layers. Pure protocol logic
  has `caps: []`; driver packages keep their own MMIO caps (`soc.Mmio`) and
  no package grants `.Net` unless it calls host sockets (tests use stub
  layers, not `.Net`). The device layers use PureBloodedRTOS tasks, timers,
  and `std.sync` primitives; RTOS stays kernel-only.
- NIC drivers live in the device repos (`chips/esp32c6`,
  `chips/esp32s3`, plus SPI Ethernet in `platform/drivers`).
  `net` owns IPv6/ICMPv6/NDP, 6LoWPAN (RFC 4944/6282), and Thread MLE/network
  data/commissioning services; the chip package owns the IEEE 802.15.4 radio
  and MAC/ACK/CSMA driver (C6 has an on-chip 802.15.4 radio).
- `pkg/http` and `pkg/tls` need no change: they consume `std.sys.Net`, and
  `pkg/tls` also consumes `std.sys.Random`.
- Verification image work lives in `apps/PureBloodedDeviceVerify` and the board
  packages in `bsp`.

## Verified seams (installed Blood 0.0.29)

Checked against the installed `~/.blood/default/share/skill/std.sig`: `Net`
(line 5716), `Poll` (5997), `Random` (4076), plus the repo sources below.

- `std.sys.Net` (`std/sys/net.blood:53`) is a shareable service defaulting to
  `Net.Live`; methods include `socket`, `bind`, `listen`, `accept`,
  `accept_nonblocking`, `connect`, `connect_start`, `connect_finish`,
  `set_nonblocking`, `local_port`, `send`, `send_from`, `send_vectored2`,
  `recv`/`recv_upto`/`recv_from`, `shutdown`, `close`, `readable`. The device
  layer implements this service over the stack; no host `Libc` calls.
- `std.sys.Poll` (`std/sys/poll.blood:578`) is a shareable service defaulting
  to `Poll.Live` with `open`, `register`, `modify`, `deregister`, `wait`,
  `close`, `batch_capacity`; the device layer maps stack socket readiness to
  `std.sys.Poller` and task-safe blocking.
- `std.sys.Random` (`std/rand.blood:194`) is a shareable service defaulting to
  `Random.Live` (`getentropy` on POSIX, `BCryptGenRandom` on Windows) with
  `bytes(n) -> Vec<u8> fails { std.os.Errno }`. The device layer needs a
  `std.sys.Random` provider backed by the chip's hardware TRNG (with startup
  health checks) before `pkg/tls` or randomized protocol secrets run on
  device.

## Layers and owners

1. **NIC / link seam** (`net.nic`): a `service` for a network interface:
   stable interface id, name, MAC, MTU, link state up/down, link type
   (Ethernet/Wi-Fi/loopback), advertised offloads, TX frame submit (buffer
   ownership), RX frame delivery, multicast filter hooks, and counters.
   Interface configuration lives in a `net.netif` service: enable/disable,
   addresses (IPv4, IPv6, link-local, static or DHCP-client assigned),
   gateway, DNS servers, routes. Wired Ethernet (internal MAC or SPI
   Ethernet) and the Wi-Fi driver's virtual Ethernet NIC both implement this
   seam.
2. **Wi-Fi service** (`net.wifi`): owns scan, station connect/disconnect,
   association/authentication and key handling, credentials
   (`std.Redacted` values from config), and link-state events. The 802.11 PHY
   and MAC sit in the device Wi-Fi driver; 802.11-to-Ethernet translation is
   the driver's job at the NIC seam. The C6 driver supplies a virtual
   Ethernet NIC to `net.netif` once association succeeds.
3. **Link layer**: Ethernet framing, ARP (IPv4), IPv6 Neighbor Discovery
   (NDP, carried in ICMPv6), loopback, and 6LoWPAN adaptation (IPHC/UDP
   compression, mesh header, fragment reassembly) for IEEE 802.15.4. NDP
   belongs to the link layer; ICMPv6 error generation belongs to the network
   layer. Thread builds on 6LoWPAN with MLE, link-local/RLOC/global addresses,
   mesh routing, network data (prefix/routes/contexts), and commissioning
   (PSKc/joiner/commissioner, dataset management).
4. **Network layer**: IPv4 and IPv6 input/output, extension-header handling
   (hop-by-hop, routing, fragment, destination options), route lookup,
   fragmentation and reassembly, ICMPv4/ICMPv6 errors and echo, MTU/PMTU
   handling, multicast (IPv4 IGMP/MLD basics). IPv6 minimum MTU 1280 and
   link-local scope handling are required before Thread.
5. **Transport layer**: UDP and TCP (control block states, MSS, windows,
   retransmit timer, keepalive, TIME_WAIT, RST handling, accept backlog).
   DNS resolver client. Optional DHCPv4/DHCPv6 client services. ICMP/UDP/TCP
   errors map to `std.sys.IoError` through one error table.
6. **Socket seam**: device `std.sys.Net` layer over the stack, plus
   `std.sys.Poll` readiness and task-safe blocking. FDs are a per-task handle
   table; no host OS syscalls or `std.os.Libc`.
7. **Buffers**: owned packet buffers with reserve/header space, chained
   segments, and explicit `clone`/share rules; zero-copy where a NIC can take
   ownership, otherwise copy. On device, buffers come from static fixed-size
   packet pools sized at init (BSS/allocator reservation) rather than the
   general heap in the hot path; host/tests may use `std.Vec`. Every queue
   and pool has a `where` byte budget.

## Security requirements (trust boundaries)

- DNS resolver: random transaction ID and source port per query from
  `std.sys.Random`; accept only replies matching transaction ID, queried
  name/type, and server endpoint; reject mismatches and never answer from a
  mismatched reply.
- DHCPv4/DHCPv6 client: random transaction/xid from `std.sys.Random`; accept
  only replies matching transaction ID, client MAC/DUID, and expected server
  port/address; validate offered address/lease options before applying.
- TCP: unpredictable initial sequence numbers (RFC 6528-style secret +
  clock mixed through `std.sys.Random`), per-connection port selection,
  strict window/sequence checks, and rate-limited RST/ACK handling.
- IPv4/IPv6 and ARP/NDP: validate lengths, checksums, hop limits, and
  neighbor solicitation targets; drop malformed frames before parsing deeper.
- IPv6/ICs: validate extension-header chains, fragment overlaps, scope/zone
  routing, MLD/NDP router/prefix lifetimes, and reject unsolicited redirects
  unless explicitly enabled.
- 6LoWPAN/Thread: bounds-check compressed headers and fragment offsets;
  enforce replay counters, MLE/network-data authentication, Thread master
  key/PSKc handling, commissioning session timeouts, and key rotation via
  pure-Blood `std.crypto`; never accept network data or joiner material from
  an unauthenticated peer.
- All outside inputs are checked at the boundary (`where` limits, `Option`,
  typed errors); packet parsers return errors rather than trapping.

## NIC offload capability contract

Each NIC advertises a `NicOffloads` value: checksum offload (TX/RX, IPv4/IPv6,
TCP/UDP), scatter-gather, VLAN tagging, TSO (TCP segmentation offload), large
receive offload, and any vendor-specific frame aggregation.

- **Negotiation at attach:** `net.nic` owns the per-interface enabled set. At
  attach, the netif config (`offloads`: auto or explicit mask) is intersected
  with the NIC's advertised set; `net.nic.enabled_offloads()` reports the
  active mask. Every feature not enabled uses the complete software path.
- **Runtime failure fallback:** if a TX offload produces a frame the link or
  peer rejects, or an RX descriptor reports an offload error, `net.nic`
  disables that feature for the interface, increments an
  `offload_fallbacks` counter, and continues in software (TX is resubmitted
  through the software path; RX is validated/checksummed in software). One
  failure never disables all offloads.
- **No hidden dependence:** drivers must not assume an offload is enabled.
  Tests run every protocol path with offloads disabled and enabled (fake NIC
  with offloads on, one with offloads off, and a fault-injecting NIC that
  forces a runtime offload failure and checks fallback + counter).

## Guide mapping (lwIP / ESP-NETIF)

- lwIP `netif` flags/addressing/input linkage -> `net.netif` service and
  `net.nic` seam; ESP-NETIF's per-interface config/driver glue -> config
  records and driver layers, not C callbacks.
- lwIP `pbuf` -> Pure-Blood packet buffer type with ownership and capacity.
- lwIP `netconn`/sockets API and `raw`/`udp`/`tcp` PCs -> Pure-Blood
  transport control blocks and the `std.sys.Net` provider.
- ESP-NETIF `esp_netif_receive`/transmit paths and event loop -> task-safe
  RX/TX queues and `std.sys.Poll` readiness, with typed errors instead of
  callbacks.

## OS integration and device order

- The stack is deterministic and test-friendly: packet codec/route/TCP state
  logic in pure functions testable without hardware; services/layers carry
  I/O, timers, and netif state. `net.nic` is a service so fake NICs test
  loopback, ARP/NDP, DHCP, DNS, TCP/UDP, retries, and offload paths.
- Bind to `std.sys.Net` and `std.sys.Poll`; the device layers run on
  PureBloodedRTOS tasks and timers. `pkg/http`/`pkg/tls` keep using the same
  services with stub providers in tests and the device layers on board.
- Wired Ethernet does not wait for Wi-Fi PHY work: its milestone comes before
  the C6 Wi-Fi NIC and exercises the same NIC seam on hardware as soon as an
  Ethernet-capable board or SPI Ethernet NIC is available. Loopback comes
  first so sockets, HTTP, and verification tests run before any hardware MAC.
- Verification image additions (owner: `apps/PureBloodedDeviceVerify` with board
  packages in `bsp`): loopback socket/HTTP test; Wi-Fi connect
  through compact GUI; DHCP/DNS; UDP and TCP client/server checks; throughput
  and offload on/off test; report honest `backend=` values (the existing
  DeviceVerify convention that names the active provider/layer, e.g.
  `backend=missing` or `backend=mac-event`).

## Milestones

1. Loopback NIC + IPv4/IPv6 L3/L4 core + `std.sys.Net` device layer; tests for
   ARP/NDP, IPv4, IPv6, ICMPv4/ICMPv6, UDP, TCP handshake/close/retransmit;
   `pkg/http` over loopback. IPv6 headers/extension headers, ICMPv6, NDP,
   SLAAC, and IPv6 UDP/TCP sockets are part of this milestone, not deferred.
2. Generic netif/route/DNS/DHCPv4/DHCPv6 services; security randomization via
   `std.sys.Random`; fake NIC tests; offload negotiation, fallback, and
   fault-injection tests. Milestone 2 owns the device `std.sys.Random`
   provider: a `std.sys.Random` layer plus chip TRNG driver (C6 TRNG binding
   in `platform/drivers` because TRNG is a platform peripheral
   like I2C/SPI, with startup health checks) and a fixed test layer. The TRNG
   binding is independent of Wi-Fi PHY and ships with milestone 2.
3. Wired Ethernet NIC behind the seam (internal MAC or SPI Ethernet driver;
   owner `platform/drivers` for the SPI Ethernet driver and the
   device repo for its NIC adapter) plus DeviceVerify loopback/IPv4/IPv6/UDP/
   TCP/offload checks; this does not depend on Wi-Fi. Decision point: if no
   Ethernet-capable board or SPI Ethernet NIC is attached when milestone 2
   completes, milestone 3 delivers the driver against the fake NIC and waits
   on hardware for the on-device checks; Wi-Fi work does not block on it.
4. ESP32-C6 Wi-Fi NIC driver and `net.wifi` service behind the link seam,
   with DeviceVerify Wi-Fi connect and IPv4/IPv6 socket checks.
5. ESP32-C6 IEEE 802.15.4 radio/MAC driver, 6LoWPAN adaptation, and Thread
   (`net.thread`: MLE, mesh routing, network data, commissioning/joiner,
   dataset/key handling) above the IPv6 core; DeviceVerify Thread scan/join/
   ping/commissioning checks and Thread-over-border-router evidence. This
   milestone requires IPv6/NDP/UDP from milestones 1-2 and the C6 802.15.4
   radio capability.
6. ESP32-S3 Wi-Fi and Ethernet NIC(s) using the same stack; NIC offloads
   enabled where present; verification image exercises each device.

## Current blockers / gaps

- A pure-Blood protocol core, `net.Netif`, `net.Nic` seam, and wired-Ethernet
  verification exist. QEMU `virt` legacy virtio-net and `sifive_u` Cadence GEM
  implement `net.Nic` and pass DHCPv4/ARP/ICMP/DNS/TCP/HTTP checks in
  `QemuDeviceVerify`/`QemuSifiveUDeviceVerify`. ESP32 wired Ethernet (internal
  MAC or SPI Ethernet), the `std.sys.Net`/`std.sys.Poll` device provider, and
  the device TRNG `std.sys.Random` layer remain open; host
  `std.sys.Net.Live`/`Poll.Live`/`Random.Live` are host OS only.
- No device `std.sys.Random` provider exists yet (needed for TLS and protocol
  randomization); milestone 2 owns the device layer and C6 TRNG binding.
- C6 Wi-Fi MAC receive ring, TX slot 0, and pure-Blood PHY channel switch are
  ported; DeviceVerify scan, open-system auth/association, WPA2-PSK/CCMP, and
  WPA3-SAE/PMF connect are hardware-validated over air with the S3 SoftAP as
  peer. C6 raw TX works on CCK rates only; forced OFDM TX sets the MAC rate and
  reports TX_DONE on both stock ESP-IDF and Blood but emits no on-air frame
  (blocked on a second C6 board or known-good OFDM capture, see
  `apps/PureBloodedDeviceVerify/docs/reviews/c6-ofdm-reference-investigation.txt`).
  C6 DHCPv4 now runs over the validated CCMP data path (net.ccmp + c6_dhcp)
  and is hardware-validated on ATT357. The lease is applied through
  `net.netif`, and over-air ARP resolution, ICMP echo, a DNS A query
  (`net.dns`), and a TCP SYN/SYN-ACK/ACK handshake plus HTTP/1.0 GET with
  status-line check and RST close on the gateway HTTP port are
  hardware-validated on the same link (`netif=1 arp=1 ping=1 dnsq=1 tcp=1
  http=1`). The socket/`std.sys.Net` device layer and the `net.wifi` service
  remain open.
- BLE MAC event path with full PHY bring-up, over-air advertising, and
  LE Secure Connections pairing plus GATT read/write/status are verified on
  C6. S3 Wi-Fi and BLE drivers have no implementation yet. IPv4/UDP loopback
  core exists; full IPv6/ICMPv6/NDP, TCP, device `std.sys.Net`/`std.sys.Poll`/
  `std.sys.Random` providers, Thread MLE peer validation (blocked on a second
  802.15.4 peer), and the S3 radio backends remain open.
