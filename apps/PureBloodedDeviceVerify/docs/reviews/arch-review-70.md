# Architecture review 70: wifirates probe FCS/PLCP length fix

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of the
uncommitted `apps/PureBloodedDeviceVerify/main.blood` diff: UART D now passes
only the 802.11 body (39 + 4-byte SSID) from `wifi_probe_request_ssid`, which
appends FCS at offset 39+ssid, because `c6_wifi_tx_rated` adds air length and
the MAC appends FCS.

Verdict: APPROVE WITH NOTES. No blocking findings.

Verified: builder body_len/total/FCS offsets, caller slice bounds, 80-byte pkt
bounds, SSID slice bounds, TX air = 47 and PLCP1 length 47, rate gating 0..3.
Notes: hard-coded 39+4 matches the current 4-byte SSIDs; `crc != 0` gating is
pre-existing; recorded this review here.

Hardware evidence on final image SHA-256
`493dafa0c16553a933f3eb538082cfc74ec3cc4c831824d0bdcde3546e1e2ee7`:
`ack wifirates ok=1 sent=4 us=25201`; S3 promiscuous capture:
RT1M rate=0, RT2M rate=1, RT5M rate=2, RT11 rate=3, all len=47. Host gate:
check ok, 478 passed, 0 lint findings. OFDM/HT/HE remain separate and
unverified on air.
