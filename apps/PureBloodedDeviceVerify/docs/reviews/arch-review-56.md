# Architecture review 56: WPA2 EAPOL extraction handles HT Control

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of the
follow-up change in `apps/PureBloodedDeviceVerify/wpa2.blood`:
`wpa2_extract_eapol` now computes the 802.11 header length as 24 bytes
(Data), 26 bytes (QoS Data), or 30 bytes (QoS Data with the Order bit and
4-byte HT Control field) instead of rejecting Order frames. Non-QoS frames
with Order are still rejected as invalid; Protected and non-FromDS frames
still rejected. Test builds a QoS+Order frame with 4 zero HT Control bytes
and asserts extraction returns 121 bytes.

Verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Notes (addressed): added a negative test for non-QoS Data with Order; the
existing QoS+Order-without-HT test remains as malformed SNAP coverage.

Author validation: `blood check .` ok, `blood test .` 471 passed,
`blood lint .` 0 findings (Blood 0.0.29 consolidated fork compiler
`/tmp/blood-dev-v29-main`, store `/tmp/stdstore-v29-main`).

Hardware evidence (C6 `/dev/cu.usbmodem3101`, final 0.0.29 image SHA-256
`7bce083b416e20e0d65dcbccd7ecf8630cd32b8a684795d4b939f78fe760204a`):
`wifi connect ok=1 backend=c6-wpa2-psk stage=9 auth=1 assoc=1 wpa2=1
status=0 tx=1 ch=1 bssid=240:129:117:4:15:254 ssid=ATT357 ssid_len=6
pass_len=10 tries=2`; 60 s reboot gate 1962 bytes, `thread_attach=`,
`phy_init=1 status=1 flags=26269352 cal0=89 cal1=1`, no panic/WDT/backtrace.
