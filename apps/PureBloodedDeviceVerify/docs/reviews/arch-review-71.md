# Architecture review 71 — WPA3-SAE/PMF connect integration (C6)

Reviewers: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two chunks.

## Chunk A — WPA3 crypto and assoc codec: APPROVE WITH NOTES

Files read: wpa2.blood 285-430, 715-737; wifi.blood 345-372, 430-460; ble_sc_crypto.blood 20-75; wpa3_sae.blood 395-405.

- NOTE wpa2.blood:717-737 — unit test covers SAE frame layout/MIC round trip; interop with ESP-IDF S3 AP covers the independent CMAC check.
- NOTE wpa2.blood:390-393 — `wpa2_eapol_whole` returns the declared full EAPOL body length including its 4-byte header (confirmed by parent at wpa2.blood:353-360), so the CMAC input bound is correct.
- INFO wpa2.blood:296 — `requires` bound is conservative by 2 bytes.
- Checked: LE16 counter || label || data || LE16(bits) SHA-256 PRF; 76-byte PTK input; M2 info 0x0108 / M4 0x0308; MIC at offset 81; AES-CMAC K1/K2; WPA3_RSNE AKM 00-0F-AC:8 and caps 0xC000.

## Chunk B — connect path: CHANGES REQUESTED on round 1, APPROVE WITH NOTES after fixes

Files read: main.blood 150-450, 1340-1370, 1845-1875; wpa3_sae.blood 1-55, 260-395.

Round 1 findings:
- HIGH main.blood:156-162 — random failure fell back to 32 zero bytes. FIXED: `wifi_random32` now propagates `std.sys.Random.bytes` error with `try`/`catch` and returns false; added `Random.Fail` test `wifi_random32 returns false when Random fails`.
- MEDIUM main.blood:1852-1855 — host-supplied slices unguarded. FIXED: checks `ss > len || sl > len - ss || ps > len || pl > len - ps` before slicing and returns `err bad_cred`. Confirmed caller passes `line[0..line_len], line_len` at main.blood:2239, so `len` is the slice length.
- LOW transition-mode SAE-without-PSK-fallback — documented contract: SAE is preferred whenever SAE AKM is advertised.

Re-review verdict: APPROVE WITH NOTES; findings 1 and 2 closed. No open blocker/high/medium findings.

Hardware: `ack wificonnect ok=1 backend=c6-wpa3-sae stage=9 auth=1 assoc=1 wpa2=1 status=0 tx=1 ch=1 basic_rates=15 rt_rate_500k=22 psk=0 sae=1 mfpc=1 mfpr=1 bssid=132:199:187:96:42:57 ssid=C6WPA3`, S3 AP event id=14 (AP_STACONNECTED); WPA2 ATT357 regression ok=1 backend=c6-wpa2-psk. Gate: check ok, 482 tests passed, 0 lint findings, C6 build ok, 60 s port stable, 15 s capture 42 status replies, 1 banner, no panic/WDT/backtrace.
