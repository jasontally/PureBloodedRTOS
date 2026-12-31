# Architecture review 54: DeviceVerify WPA2-PSK primitives

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`apps/PureBloodedDeviceVerify/wpa2.blood` (new file, 575 lines): SHA-1,
HMAC-SHA1, PBKDF2-HMAC-SHA1 PMK, IEEE 802.11 SHA-1 PRF PTK, WPA2-PSK M2/M4
builders, constant-time MIC verify, EAPOL extract/wrap, tests.

Initial verdict: CHANGES REQUESTED (one high, four medium, three low).

Root-cause finding during hardware debug: `wpa2_prf_48` started the PRF
counter at `gen = 1` instead of 0, so PTK/MIC never matched the AP; the
original test vector had been generated with the same wrong counter.

Resolved during review:
- High: M4 EAPOL length field is now `len - 4` (0x5F), with test assert on
  `m4[2] == 0`, `m4[3] == 0x5F`, and `wpa2_eapol_whole == 99`.
- Medium: `wpa2_pmk` has `requires` 8..63 byte passphrase, 1..32 byte SSID
  and no silent truncation; `wpa2_prf_48` bounds label+data+2 <= 128.
- Medium: `wpa2_eapol_mic_ok` hashes only the declared EAPOL whole length
  (`wpa2_eapol_whole`), ignoring trailing bytes; test covers trailing byte.
- Medium: tests added for negative EAPOL extraction (wrong BSSID, Protected,
  Order/HT-Control, bad SNAP), malformed parser lengths, and swapped
  AA/SPA and nonce ordering in `wpa2_ptk`.
- Low: `wpa2_eapol_replay`/`nonce` have `requires e.len() >= 99`; wrap masks
  sequence to 12 bits; Order bit handling later changed from reject to
  proper 30-byte QoS+HT-Control header parsing (see review 56).

Re-review verdict: APPROVE WITH NOTES. No blocker/high/medium findings.
Notes: conservative Order-bit rejection is fine for EAPOL; callers must run
`wpa2_eapol_info`/`wpa2_eapol_whole` before helpers; key material is not
zeroized (future `std.crypto.Secret` option); PTK/M2 vector matches standard
PRF (counter 0) but its Python generator is not committed.

Hardware evidence (C6 `/dev/cu.usbmodem3101`, image SHA-256
`ac776586edc163e05682a3918cef4b862da1e9988b4b6ada2d848b1b6f5a6823`):
`wifi connect ok=1 backend=c6-wpa2-psk stage=9 auth=1 assoc=1 wpa2=1
status=0 tx=1 ch=1 bssid=240:129:117:4:15:254 ssid=ATT357 ssid_len=6
pass_len=10 tries=1`; 60 s reboot gate 1881 bytes, `thread_attach=`, no
panic/WDT/backtrace. Independent Python HMAC-SHA1 verified the captured
AP M1/SNonce PTK and correct M2 MIC only after the counter fix.

Author validation: `blood check .` ok, `blood lint .` 0 findings, `blood test .`
471 passed (final 0.0.29 riscv fork compiler).
