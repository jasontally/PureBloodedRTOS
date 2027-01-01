# Architecture review 67: RSN IE parsing and WPA3 capability reporting

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of uncommitted
`apps/PureBloodedDeviceVerify/wifi.blood` and `main.blood` after commit
8231b14: RSN IE (tag 48) parsing into WifiBss rsn/mfpc/mfpr/akm_psk/akm_sae,
AKM OUI 00-0F-AC types 2 (PSK) and 8 (SAE), RSN capabilities bits 7 MFPC and
6 MFPR, bounds-checked pair/AKM counts with a 32 cap; `WifiScanResult` loses
Copy (large_copy_struct lint) with callers checked; WifiConnectResult carries
the four flags; scan/connect acks print psk/sae/mfpc/mfpr; synthetic RSN
beacon test plus truncated RSN IE test.

Verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Low findings addressed:
- Added a truncated-RSN test: `rsn=true` with all AKM/MFPC/MFPR flags false,
  documenting that RSN presence is reported before bounds checks.
- Existing ack duplication matches the file style and is left as noted.

Checked: IE bounds, u64 offsets/counts, count caps, little-endian capabilities,
RSN field layout, Copy removal call sites.

Hardware evidence on final image SHA-256
`e09d8c4b7ac48feeae8a3333ac2e68bb822bee00e06451e006c8f5b141ee6148`:
`ack basicscan ok=1 found=1 frames=1 ch=10 ... rsn=1 psk=1 sae=0 mfpc=0
mfpr=0 ssid=2WIRE657`; ATT357 connect ack reported `psk=1 sae=0 mfpc=0
mfpr=0 bssid=240:129:117:4:15:254 ssid=ATT357` (connect itself can fail
transiently on scan/auth/M1 timing). Both APs are WPA2-only, so WPA3-SAE/PMF
validation needs a WPA3 AP; Thread validation needs a second 802.15.4 peer.
60 s reboot gate clean: 1963 bytes, thread_attach=1, phy_init=1 status=1
flags=26269352, no panic/WDT/backtrace. Host gate: check ok, 476 passed,
0 lint findings.
