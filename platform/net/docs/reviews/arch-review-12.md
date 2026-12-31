# Architecture review 12: Thread MLE security codec and shared AES-CCM owner

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviews of:
- `platform/net/aes_ccm.blood` (complete ~240 lines): shared pure-Blood
  AES-128 block and AES-CCM* seal/open for Thread MLE and BLE wrappers.
- `platform/net/thread_mle.blood` (complete ~288 lines): MLE security header,
  secured/unsecured message build/decrypt, MLE TLV lookup.
- `apps/PureBloodedDeviceVerify/ble_crypto.blood` (~205 lines) and
  `ble_sc_crypto.blood` lines 35-80: delegation to the shared AES/CCM owner.

Final verdicts: APPROVE WITH NOTES for all three review sessions. No
blocker/high/medium findings open.

Resolved during review:
- Medium: `mle_decrypt_message` now requires `plain_out.len() >= enc_len`
  (ciphertext + MIC) before copying; short-buffer test added.
- Medium: local AES/CCM copy removed; `platform/net/aes_ccm.blood` is the
  shared owner (std.crypto 0.0.26 exposes AES-GCM only). BLE crypto and BLE SC
  crypto call `net.aes128_encrypt` and `net.aes_ccm_star_*`.
- Medium: empty-AAD CCM bug fixed: B0 Adata flag is 0x49 only for non-empty
  AAD, otherwise 0x09, and AAD blocks are skipped. Node/OpenSSL reference
  (AES-128-CCM, tag length 4, 13-byte nonce, empty AAD, plaintext `010203`)
  gives `1736b7a701acdd`; pinned by test. Non-empty MLE reference (42-byte AAD)
  gives `00150403020100000001024fdd4e3d9524ea8864ecaa3619610379f785`.
- Low: dead branch removed from `mle_tlv_find`; decrypt tests cover wrong key,
  wrong sender_ext, wrong sender/receiver IPv6, tampered MIC and short buffer.
- Low: BLE decrypt now scrubs its temporary plaintext buffer on success; old
  arch-review-44 AES owner reference updated.
- Low accepted: AES table lookups are not constant-time (documented ceiling);
  MIC bytes are not zeroed on failure (failure returns None and plaintext is
  zeroed); AAD block indentation style only; caller owns sender_ext/key
  selection (documented for future UDP layer).

OpenThread cross-check confirmed by reviewer: security control 0x15, 10-byte
header layout/endianness, key index `(seq & 0x7F) + 1`, IID->ext addr toggle
0x02, 13-byte nonce ext+counter BE+level 5, 42-byte AAD sender||receiver||
header, suite 0/0xFF, tag 4.

Author validation: blood check ok, blood lint 0 findings, blood test 452 passed.
