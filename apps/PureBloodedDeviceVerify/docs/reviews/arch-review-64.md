# Architecture review 64: Wi-Fi basic-rate parsing and mode commands

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of the
uncommitted `apps/PureBloodedDeviceVerify/wifi.blood` and `main.blood` changes
after commit c12ad2f: Supported/Extended Supported Rates IE parsing (tags 1
and 50) into 4-bit supported/basic masks for legacy 802.11b rates
1/2/5.5/11 Mbps, `wifi_rt_basic_rate_code` selecting the fastest AP-basic rate
with 1 Mbps fallback, `WifiConnectResult` fields and connect ack output,
UART `B` (`basicscan`) live beacon report, `N` (`wifimode`) RealTime/BestEffort
toggle with fixed 1 Mbps `tx_rate_500k=2`, X `ok` requiring Wi-Fi RX started
instead of ambient frames, unit tests, and parser updates.

Verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Low findings resolved:
- `N` now passes `WIFI_RATE_1MBPS` and the comment states the 1 Mbps rate code
  0x02 instead of "(0)".
- `basicscan ok` is now `ws.found`; an AP with no rate IE still reports ok=1
  with `basic_rates=0`, using the documented 1 Mbps fallback.

Checked: mask bit mapping (0x02/0x04/0x0B/0x16), tag 1/50 shared branch,
basic bit from raw 0x80, low 7-bit mask before lookup, test vectors including
a non-basic 11 Mbps not being chosen over basic 2 Mbps, IE bounds check.

Hardware evidence on final image SHA-256
`893a8064f06585231106caa1a6206545c7f27b64103679373023ec14bf7a8c13`:
`ack basicscan ok=1 found=1 frames=1 ch=10 basic_rates=15 supported_rates=15
rt_rate_500k=22 ssid=2WIRE657 us=4298066` (and ch=1 ATT357 earlier with the
same masks/rate); `ack wifimode rt=0 ... tx_rate_500k=2`; X_RT/X_BE ok=1;
60 s reboot gate clean (1960 bytes, phy_init=1 status=1 flags=26269352, no
panic/WDT/backtrace). Host gate: check ok, 476 passed, 0 lint findings.
