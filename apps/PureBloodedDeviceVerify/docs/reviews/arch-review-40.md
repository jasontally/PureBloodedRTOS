# Architecture review 40: BLE Legacy Just Works SMP pairing, LL encryption, AES/CCM

Two fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review chunks.

## Chunk A: pairing state machine (main.blood 140-530, .BlePair arm, needs)
Initial verdict APPROVE WITH NOTES.
- Medium: predictable PRNG seed feeding pairing randoms/SKD/IV. Fixed by removing
  xorshift and using `std.sys.Random` layer `Random.C6` backed by C6 LPPERI
  hardware RNG (chips/esp32c6/trng.blood).
- Medium: LL_ENC_REQ ignoring while queued/no stage guard. Fixed to require
  stage==3 && rn>=23 && !txq_pending, otherwise increments dropped.
- Low: SMP Confirm/Random stage guards added (stage 1 / stage 2).
- Low: txbuf early return without summary accepted (diagnostic only).
- Note: `paired` set on tx_new after central encrypted START_ENC_RSP verified.

Fresh re-review verdict APPROVE WITH NOTES. No blocker/high/medium.
- Low accepted: if Random.bytes fails, smp_err is set and ble_conn_run returns
  false (link not reported paired) though ENC_RSP still goes out; fail-closed
  outcome preserved.
- Note: dispatch/handle_uart_command bodies were not re-read; only needs clauses
  changed.

## Chunk B: crypto (ble_crypto.blood complete, trng.blood complete)
Initial verdict CHANGES REQUESTED.
- High: xorshift PRNG for pairing randoms/SKD/IV. Fixed by deleting it and using
  hardware RNG via `std.sys.Random`.
- Medium: ble_ll_nonce counter not masked to 39 bits. Fixed mask 0x7F_FFFF_FFFF
  and test bit39.
- Medium: decrypt wrote unauthenticated plaintext before MIC failure. Fixed
  zeroing out on failure.
- Medium: AES table timing ceiling undocumented. Added comment naming ceiling
  and hardware AES upgrade path.
- Low: partial vectors/no tests for sm_e/session key/nonce. Expanded full
  16-byte AES/c1/s1 vectors, added sm_e/session-key/nonce tests, full 14-byte
  CCM vector.
- Low: Random.C6 `fails { std.os.Errno }` kept to satisfy trait signature.

Fresh re-review verdict APPROVE WITH NOTES. No blocker/high/medium.
- Low: expanded CCM vector and bit39 nonce test in final change.
- Info: TRNG startup health-check suite remains documented ceiling in trng.blood;
  register addresses from ESP-IDF C6 headers and hardware pairing verifies path.

Author validation: blood check . ok, blood lint . 0 findings, blood test . 421
passed. Hardware image de16f8bd238c97720f7d0be19eb0b2c2be18920ac69d098f77abae688bda500e;
60 s gate passed; boot capture green/no faults. C6: `ble conn events=24 heard=24
missed=0 tx=24 new=24 sn=1 nesn=0 ll=5 ll_op=6 smp=3 smp_code=4 drop=0 stage=9
paired=1 err=0`, `ble pair ok=1 backend=adv-listen connect_req=1 pairs=1`. S3
NimBLE: Connection established, encryption change event status=0, then
supervision timeout after C6 stops 24 events.
