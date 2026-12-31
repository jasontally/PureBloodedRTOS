# Architecture review 17: 802.15.4 link-layer MAC security

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`platform/net/ieee802154_security.blood` (~222 lines): IEEE 802.15.4-2015
Thread MAC data-frame security (extended ext/ext, PAN compression, KeyIdMode1,
Enc-MIC-32, 27-byte header AAD, 13-byte nonce, shared AES-CCM* seal/open).

Final verdict: APPROVE WITH NOTES. No blocker/high/medium findings open.

Resolved during review:
- High: nonce reverses wire-order source extended address into OpenThread
  internal ExtAddress byte order; Node/OpenSSL vector updated and pinned
  (nonce `01000000000000020102030405`, PSDU
  `69ec073412020000000000000202000000000000010d0403020102668051a218201b36f9`).
  Thread MLE nonce uses canonical internal ext from IPv6 IID, no reversal.
- Medium: length check before header subtraction; 10-byte frame reject test.
- Low: sequence-suppression bit rejected and tested; ciphertext payload tamper
  test added; malformed-header vs auth-failure doc corrected; test comment fixed.

OpenThread cross-check confirmed: FCF 0xEC69 bits, aux control 0x0D, 27-byte
header layout, MIC-32=4, AAD=MAC header, frame counter LE in frame/BE in nonce,
Nonce::InitFrom ext+counter+level, key index `(seq & 0x7F)+1` from earlier
DetermineKeyIndexFor check (note N2 accepted).
Notes accepted: caller must perform replay checks via thread_neighbor; only
extended-address Enc-MIC-32/KeyIdMode1 profile implemented, no IE/short secured
frames, no key derivation/rollover.

Author validation: blood check ok, blood lint 0 findings, blood test 461 passed.
