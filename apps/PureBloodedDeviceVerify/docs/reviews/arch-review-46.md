# Architecture review 46: pure-Blood LE Secure Connections SMP responder

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`apps/PureBloodedDeviceVerify/ble_sc_smp.blood` (complete, 427 lines): LE SC
Just Works SMP responder built on ble_sc_crypto (f4/f5/f6) and ble_sc_p256
(ECDH), with state machine and simulated initiator/responder host tests.

Final verdict: APPROVE WITH NOTES. No blocker/high findings open.

Resolutions:
- Medium invalid-curve validation depended on p256_ecdh: confirmed
  ble_sc_p256.p256_ecdh checks p256_on_curve before scalar_mul; added explicit
  off-curve all-zero peer public key rejection test through SMP state machine.
- Medium failure tests missing: added zero private key fail-closed,
  out-of-order Confirm in Idle, peer Pairing Failed preserving peer error,
  peer public key equal to own rejected (X and Y), off-curve key rejected,
  confirm/random mismatch, and bad DHKey check tests.
- Low bonding bits: response bonding bits now intersection of our and peer
  bonding bits with SC always set.
- Low self-key check: compares both X and Y.
- Low peer Pairing Failed 0x05: handled preserving peer error code.
- Low style indentation and extra blank line fixed.
- Note private scalar range check relies on p256_public_from_private Option
  zero-key rejection (tested in P-256 review 45).
- Note BLE connection loop wiring remains pending.

Author validation: blood check ok, blood lint 0 findings, blood test 442 passed.
Next: wire LE SC + GATT/ATT into the BLE connection loop, then hardware test
when the S3 peer is available.
