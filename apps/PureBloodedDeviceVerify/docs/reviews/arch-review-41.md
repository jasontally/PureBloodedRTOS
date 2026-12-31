# Architecture review 41: C6 Wi-Fi passive scan backend in DeviceVerify

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`apps/PureBloodedDeviceVerify/wifi.blood` 59-135, `main.blood` 44-105, 720-725,
795-821, 1155-1177 and UART loop dispatch.

Verdict: APPROVE WITH NOTES. No blocker/high findings.

Notes and resolutions:
- Low (main.blood .WifiScan log): probe request was built/printed although the
  scan is passive RX only. Fixed: log now prints `wifi scan mode=passive ...`
  and does not claim a sent probe. Probe builder remains unit-tested for future
  TX/connect work.
- Low (main.blood boot fallback): `full_phy_init` None now prints
  `phy_fallback=1` before using default PHY params.
- Low (wifi.blood hidden SSID): zero-length SSID no longer stops the scan;
  `found` is set only when `ssid_len > 0`, so scans keep looking for a named AP.
- Low (TX enable reset): `c6_phy_wifi_enable_set(true)` remains set after scan;
  accepted single-use flow note.
- Info: scan stops at first BSS; channels 1..13 sequential 180 ms dwell.

Author validation after fixes: `blood check .` ok, `blood lint .` 0 findings,
`blood test .` 423 passed. Hardware image
`bf919a1c4ae0c79abea477eddc02042f7c0518676f8f542f5e76f216e9f786f1`; 60 s reboot
gate passed; boot capture bytes=2009 no panic/WDT/backtrace (`silent=1
mp3_pcm=1 lp_core=1 phy_init=1 ble_mac_tx=1 ble_ll=1`); UART scan found over-air
AP `wifi scan mode=passive ok=1 backend=c6-mac-rx frames=2 channels=1 ssid_len=6
ssid=ATT357 ch=1 priv=1 scans=1`. Earlier runs also found NETGEAR92,
DogHouse731. `.WifiConnect` remains `backend=missing` (TX/auth/assoc/WPA2 open).
