# Architecture review 45: pure-Blood NIST P-256 ECDH

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`apps/PureBloodedDeviceVerify/ble_sc_p256.blood` (complete, ~423 lines):
field/scalar limbs arithmetic, Jacobian point double/add, scalar multiply,
public key derivation, on-curve validation, ECDH, tests.

Final verdict: APPROVE WITH NOTES. No blocker/high/medium findings open.

Resolutions:
- High secret-dependent timing branches: explicit ceiling/upgrade-path comment
  on scalar_mul naming the bit branch, field compare branches, inversion, and
  upgrade path (Montgomery + constant-time select/ladder or hardware crypto);
  re-review accepted documented boundary (no long-term keys to untrusted local
  observer until then).
- Medium zero private key mapped to 1: p256_public_from_private now returns
  Option<P256Public> and returns None for k mod n == 0; test added.
- Low dead lines removed; comment added for rejecting valid X=0 point (~2^-256)
  in ECDH; doc wording changed to "Bit-serial scalar reduction modulo n".
- Note bit-serial reduce512/256 multiply is slow; measure on device before BLE
  SC timeout reliance (upgrade path noted).
- Constants P/P-2/n/b/Gx/Gy match NIST little-endian limbs; 2G/3G known answers,
  ECDH shared-secret symmetry, off-curve reject, and zero-key reject tested.

Author validation: blood check ok, blood lint 0 findings, blood test 438 passed.
Next: LE SC SMP pairing state machine using these primitives and ble_sc_crypto.
