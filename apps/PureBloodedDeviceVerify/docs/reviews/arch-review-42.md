# Architecture review 42: C6 Wi-Fi TX and open-system auth/association connect

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`apps/PureBloodedDeviceVerify/wifi.blood` lines 136-278 and `main.blood`
`.WifiConnect` arm.

Verdict: APPROVE WITH NOTES. No blocker/high findings.

Notes and resolutions:
- Low (wifi.blood assoc request length): `total = 38 + len` included two trailing
  zero bytes. Fixed to `36 + len`; test expects 39 bytes for SSID `aaa`; hardware
  S3 log now shows assoc frame len=43 with FCS (39 + 4), station joins.
- Low (response parsers frame bounds): added `frame.len() < 30` guard before
  indexing all auth/assoc fields.
- Low (SSID log framing): existing `put_ascii` maps non-printable bytes to `?`.
- Note (`wifi_ssid_len` slice bound): setter enforces MAX_CRED/32 in verify.blood.
- Author validation after fixes: check ok, lint 0 findings, 427 tests passed.
