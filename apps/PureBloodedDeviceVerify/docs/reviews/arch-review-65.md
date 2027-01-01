# Architecture review 65: rate-aware Wi-Fi TX on ESP32-C6

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of the
uncommitted `chips/esp32c6/wifi.blood` and `apps/PureBloodedDeviceVerify/main.blood`
changes after commit 40ae9d5: `c6_wifi_rate_index` mapping legacy 802.11b rate
codes (0x02/0x04/0x0B/0x16 -> 0/1/2/3, unknown -> 0), `c6_wifi_tx_plcp1`
(air length bits 0..11, rate index bits 12..16), `c6_wifi_tx_rated` with
rate_index <= 3 validation writing PLCP1 at MAC+0x1488, `c6_wifi_tx` as the
rate-0 wrapper, mock test extension; WPA2 connect path using
`c6_wifi_tx_rated(..., c6_wifi_rate_index(res.rt_rate_code))` for all five
auth/assoc/EAPOL frames; UART `D` (`wifirates`) sending four probe requests
with SSIDs RT1M/RT2M/RT5M/RT11 at rate indices 0..3; parser kind 16, test and
help update.

Verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Notes resolved:
- PLCP1 doc now cites the C6 libpp blob layout (`mac_tx_set_plcp1`) rather
  than implying a repo symbol.
- `wifirates` is documented as a diagnostic that leaves channel 1 and the MAC
  initialized.
Checked: PLCP1 layout matches existing `C6_WIFI_TX_LEN_REG = base+0x1488`;
max air length 1504 fits 12 bits; rate 0 equals old `air` write; bounds reject
rate_index > 3 and bad lengths; 5 connect call sites replaced; test covers
mapping, bit layout, index 3, rejection; host gate passes.

Hardware evidence on final image SHA-256
`64f8605c3ad39e68c6de52071eacdf23a1d600ee32ec9467c069d90e845911b9`:
C6 `ack wifirates ok=1 sent=4 us=26225`; S3 Wi-Fi promiscuous sniffer
captured `RT1M rate=0`, `RT2M rate=1`, `RT5M rate=2`, `RT11 rate=3`
(sig_mode=0, len=51, rssi -29..-30). 60 s reboot gate clean (1964 bytes,
phy_init=1 status=1 flags=26269352, no panic/WDT/backtrace).
Host gate: check ok, 476 passed, 0 lint findings with
`/tmp/blood-dev-v29-final` + `/tmp/stdstore-v29-final`.

Remaining ceiling: only legacy 802.11b basic rates are rate-aware; OFDM/HT/
VHT/HE non-real-time rates remain future best-effort work.
