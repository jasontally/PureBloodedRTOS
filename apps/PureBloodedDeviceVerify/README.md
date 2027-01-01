[![PureBloodedDeviceVerify — Hardware checks for the board family](assets/og.svg)](https://github.com/jasontally/PureBloodedRTOS/tree/main/apps/PureBloodedDeviceVerify)

# PureBloodedDeviceVerify

![DeviceVerify on ESP32-S3 and ESP32-C6](../../assets/deviceverify-s3-c6.gif)

This is the stack's hardware verification image. It boots a board and exercises
its hardware through the same driver, BSP, runtime, and RTOS layers the demos
use, so bring-up, compiler rebases, and board changes have one repeatable "is
this board healthy?" check that is independent of any one demo. It can be driven
entirely over USB-Serial/JTAG (`P x y`, `T x y down`, `H`, `S`, `C ssid pass`),
which is how the touch indicators in the clip above were recorded. Paths that
are not ported yet report `ok=0` rather than a false success.

Cross-device hardware verification image for the PureBlooded board family,
first running on the Waveshare ESP32-C6-Touch-AMOLED-1.8 (368x448 CO5300/CST820).

Current milestone:
- `font.blood`: compact 3x5 uppercase/positional glyph table and text metrics.
- `verify.blood`: adaptive verification menu layout, pure input/action state
  machine, synthetic touch shim (`sim_touch_check`), 5-point registration
  checks with pixel error, and microphone metrics. The TONE tile decodes the
  first-party flac sweep (100 Hz..16 kHz, 48 kHz mono s16).
- `render.blood`: RGB565 row renderer for the seven-tile menu (MIC, TONE,
  TOUCH, REG, WIFI, BLE, MOTION), registration, compact Wi-Fi provisioning,
  BLE pairing, and live motion readings.
- `lp_core/` + `lp_core_image.blood`: Blood LP-core self-test program linked
  at LP SRAM 0x50000000 (668 bytes); generated word image is loaded by the
  verification boot self-test and `L` command. It writes marker 0xC6C0B007 and
  keeps incrementing a shared counter so the HP core can prove LP-core
  execution while the HP core stays active.
- `main.blood`: C6 wiring over the board package (streams 16-row batches
  through the SPI2 GDMA display path):
  - Silent boot self-test: simulated touch taps on `MIC` and `TOUCH` run a
    microphone capture and touch-shim check with no sound.
  - Menu tiles: `MIC` (capture + level check), `TONE` (user-triggered
    FLAC frequency-sweep playback at volume 50 after the amplifier startup
    wait, always restores volume 0, mute, amplifier off), `TOUCH` (synthetic shim), `REG` (manual
    touch/display registration with a ~250 ms cooldown between points),
    `WIFI` (compact character-picker SSID/password input with a large
    two-column PREV/NEXT, ADD/DEL, FIELD/SCAN grid, full-width CONNECT and
    BACK), `BLE` (full-width stacked ADV/PAIR and BACK pairing screen), and
    `MOTION` (live QMI8658 accelerometer milli-g / gyro dps readout and
    ACC 1G OK check, with NO IMU / READ FAIL error state).
  - BLE advertising and pairing (`ble.blood`, `ble_ll.blood`,
    `ble_sc_smp.blood`, `ble_gatt.blood`): builds the legacy ADV_IND PDU
    (flags + complete local name PUREBLOOD-C6), runs the pure-Blood C6 BLE
    MAC/BTBB and RF PHY front end, and on `PAIR` advertises connectable on
    channels 37/38/39. After CONNECT_IND it runs LL control exchange, Legacy
    Just Works or LE Secure Connections Just Works SMP, LL AES-CCM encryption
    and the ATT/GATT server (device info plus Verify Value 0xAA01 and Verify
    Status 0xAA02). If the central does not start SMP within 10 connection
    events, the peripheral sends an SMP Security Request (LE Secure
    Connections, no bonding/MITM) so a standard central can start pairing.
    Hardware-validated with an ESP32-S3 NimBLE central in both directions:
    central-initiated pairing and GATT service discovery/read/write/status
    (`stage=9 paired=1 err=0`, `status=0`), and peripheral-initiated Security
    Request pairing (`encryption change event; status=0`, same GATT checks).
    macOS CoreBluetooth connected but timed out during pairing in this test
    environment, so it is not yet listed as validated.
  - Wi-Fi (`wifi.blood`, `wpa2.blood`, `wpa3_sae.blood`, `c6_dhcp.blood`):
    raw C6 probe/scan and UART `C <ssid> <password>` connect. WPA3-SAE
    (hunting-and-pecking P-256, PMF-required RSNE, commit/confirm auth,
    SHA-256 PTK, AES-128-CMAC EAPOL MIC) is used when the BSS advertises SAE
    AKM; otherwise WPA2-PSK (PBKDF2 PMK, HMAC-SHA1 4-way) is used.
    Hardware-validated against an ESP32-S3 WPA3-SAE/PMF-required SoftAP
    (`C6WPA3`): `ack wificonnect ok=1 backend=c6-wpa3-sae stage=9 auth=1
    assoc=1 wpa2=1 ... psk=0 sae=1 mfpc=1 mfpr=1`. After M4 the client runs
    DHCPv4 directly over the CCMP data path (net.ccmp AES-CCM M=8 data frames
    with the PTK temporal key, monotonic TX/RX PNs, LLC/SNAP/IPv4/UDP):
    hardware-validated against ATT357 WPA2-PSK:
    `ack wificonnect ok=1 backend=c6-wpa2-psk stage=9 auth=1 assoc=1 wpa2=1
    status=0 tx=1 ch=1 ... ssid=ATT357 ssid_len=6 dhcp=1 dhcp_stage=26
    dhcp_tx=2 dhcp_rx=2 ip=192.168.1.106 subnet=255.255.255.0
    gw=192.168.1.1 dns=192.168.1.1 lease=43200 ... attempts=1` (the same ack
    line continues with the net fields below). After DHCP the
    lease is applied through `net.netif` and the same CCMP link runs ARP
    resolution for the gateway, an ICMP echo request/reply, a DNS A query
    (`example.com` via the DHCP DNS server, `net.dns`), and a TCP
    SYN/SYN-ACK/ACK connect to the gateway HTTP port followed by an HTTP/1.0
    GET with status-line check and RST close. Hardware-validated on ATT357:
    `netif=1 prefix=24 arp=1 ping=1 dnsq=1 dns_ip=172.66.147.243 tcp=1
    http=1 net_tx=7 net_rx=6`. WPA3-SAE still associates with
    `backend=c6-wpa3-sae`; DHCP and later over-air checks over WPA3 use the
    same CCMP path and have not been separately recorded yet.
  - Radio bring-up: boot enables the modem/PHY power+clock domains
    (`c6_modem_phy_enable`) and runs the pure-Blood BT baseband v2 init
    (`c6_bt_bb_v2_init`), reporting `bt_bb_init=1 bb2008=... bb2018=...`.
    Boot also runs the pure-Blood BLE MAC TX event path and reports
    `ble_mac_tx=1`; BLE over-air advertising and pairing are validated as
    described above.
  - Registration screen: 5 targets; each tap logs target, touch coordinate,
    pixel error, max error, and final pass/fail against 40 px tolerance.
  - Audio stays silent by default; only a `TONE` tap enables the amplifier.
  - Silent LP-core boot self-test: loads/starts the LP program and checks the
    marker plus counter advance (`lp_core=1 lp_counter=...`). UART `L` rechecks
    liveness (`ack lp ok=1 counter=... us=...`); measured ~3-6 us for the check.
  - UART harness (USB-Serial-JTAG, 115200 8N1, newline-terminated):
    `H` help, `S` status, `K` PCF85063 RTC self-test (`ack rtc ok=1 ...`),
    `A` AXP2101 battery probe, `G` live BOOT button + raw touch sample, `L` LP-core check, `T <x> <y> <down>` single touch
    down/up, `P <x> <y>` simulated tap. Commands use the same touch shim/state machine
    as the panel and reply `ack ... us=<first-byte-to-ack> draw_us=<redraw>`
    (or `err ...`). Measured on C6: status ~0.03 ms, full redraw ~151 ms
    (optimized from ~226 ms by row-fill/text fast paths), plus action time
    for MIC capture or TONE playback.

The UI uses the 448 px row-buffer ceiling and rejects smaller than 200x200,
wider than 448 px, or odd-height panels with a serial message.

Hardware verification logs are recorded after each flash gate. Flash the app
image to the factory partition at `0x100000`; keep the stock IDF bootloader
and partition table at `0x0`/`0x8000` (this image is not a merged bootloader).

## Stack layers

See [Stack layers](../../README.md#stack-layers) in the root README for the diagram, layer map, and dependency table.
