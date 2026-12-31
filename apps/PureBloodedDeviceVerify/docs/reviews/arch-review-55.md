# Architecture review 55: DeviceVerify WPA2 connect flow

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`apps/PureBloodedDeviceVerify/main.blood` and `wifi.blood` changes:
display 2-row stack batch buffer (heap leak fix), scan dwell/reset delays,
`wifi_wait_eapol`, `wifi_connect_c6` WPA2-PSK 4-way handshake (M1->M2,
M3->M4, M1 retry), secure assoc request with RSNE, probe-request SSID
variant, `WifiConnectResult` wpa2_ok/status, dispatch fields.

Initial verdict: APPROVE WITH NOTES (one medium, four low/info).

Resolved during review:
- Medium: bad-MIC M3 frame is ignored and the loop keeps listening instead
  of aborting with stage 15, so spoofed frames cannot end a valid handshake.
- Low: MIC verification uses the declared EAPOL whole length (see review 54).
- Low: removed dead `keep` variable in scan loop; updated probe-request doc.
- Medium raised on follow-up (changed-ANonce M1): removed PTK recompute on a
  changed-ANonce M1; such M1 is ignored so a spoofed M1 cannot replace the
  active PTK and stall M3. M2 is resent only for the active ANonce.
- Note: M3 replay-counter equality with M1 was not added; EAPOL replay
  counters advance from M1 to M3, and the MIC authenticates the counter.

Re-review verdict: APPROVE WITH NOTES. No blocker/high/medium findings remain.
Info notes: an authenticated M3 exits the loop, so a lost M4 will time out;
`wpa2_ok` means M4 was transmitted (GTK/data keys and DHCP are later).

Hardware evidence (C6 `/dev/cu.usbmodem3101`, image SHA-256
`ac776586edc163e05682a3918cef4b862da1e9988b4b6ada2d848b1b6f5a6823`):
`wifi connect ok=1 backend=c6-wpa2-psk stage=9 auth=1 assoc=1 wpa2=1
status=0 tx=1 ch=1 bssid=240:129:117:4:15:254 ssid=ATT357 ssid_len=6
pass_len=10 tries=1`; repeatable from fresh boot; 60 s reboot gate clean.
Final 0.0.29 image SHA-256
`7bce083b416e20e0d65dcbccd7ecf8630cd32b8a684795d4b939f78fe760204a` also
reached stage 9 on ATT357 (`tries=2`) and passed the 60 s reboot gate.

Author validation: `blood check .` ok, `blood lint .` 0 findings, `blood test .`
471 passed.
