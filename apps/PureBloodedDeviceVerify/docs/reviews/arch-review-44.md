# Architecture review 44: pure-Blood LE Secure Connections crypto primitives

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`apps/PureBloodedDeviceVerify/ble_sc_crypto.blood` (complete, 215 lines):
AES-CMAC (RFC 4493) and Core Vol 3 Part H f4/f5/f6/g2 built on the existing
pure-Blood AES-128 encrypt (now owned by the shared `platform/net/aes_ccm.blood`; originally in ble_crypto.blood).

Final verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Resolutions:
- Low hidden helpers visibility: sc_reverse, sc_reverse16, cmac_dbl marked
  `priv fn`; fresh re-review confirmed.
- Low discarded sc_reverse bool: accepted; all sizes compile-time constants,
  needles/assert not required for current callers.
- Low u64 overflow len+15 in CMAC: accepted; BLE message sizes far below limit.
- Info key material not wiped from stack: accepted ceiling for this layer.
- Note aes128_encrypt resolution from same namespace confirmed by tests.

Tests: RFC 4493 empty and 16-byte vectors; f4 confirm, f5 MacKey/LTK, f6 check,
and g2 passkey NimBLE/Core sample vectors. Author validation: blood check ok,
blood lint 0 findings, blood test 436 passed. P-256 ECDH and LE SC SMP state
machine are later work.
