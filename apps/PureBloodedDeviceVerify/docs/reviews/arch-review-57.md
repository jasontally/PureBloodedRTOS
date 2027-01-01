# Architecture review 57: BLE LE SC Just Works responder handshake

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`apps/PureBloodedDeviceVerify/ble_sc_smp.blood` changes: Just Works responder
sends Pairing Confirm with `ri=0` after PublicKey via `sc_smp_confirm_pdu`,
stores a peer Confirm if one arrives (without duplicating our Confirm), verifies
the peer Random against `f4(peer_pub.x, pub_key.x, peer_nonce, 0)` when a peer
Confirm was received, and accepts a peer Random without peer Confirm for
NimBLE-style Just Works initiators. Removed unused `WaitConfirm` state and
`peer_confirm`/`local_confirm` dead fields; restored conditional
`peer_confirm`/`peer_confirm_valid` and `SMP_SC_ERR_CONFIRM_MISMATCH`.

Final verdict: APPROVE WITH NOTES. No open blocker/high/medium findings.

Resolved during review:
- Medium: inbound SC SMP PDUs were dropped while `txq_pending`; `main.blood`
  now uses a one-slot SC response outbox (`sc_q`) and drains it when the TX
  queue is free, and clears `sc_active` on overflow.
- Duplicate responder Confirm: `WaitRandom` returns 0 for a peer Confirm
  because our Confirm was already queued after the Public Key.
- Note/comment: documented the Just Works peer-Confirm omission deviation and
  the upgrade path (require Confirm once peer interop is settled).
- Note: second peer Confirm is rejected (`peer_confirm_valid` already set).
- HIGH initially raised (accepting Random without peer Confirm): settled with
  captured NimBLE central wire evidence (`/tmp/s3_ble_dbg10.txt`): after
  receiving our responder Confirm (CID 6 SMP code 0x03), NimBLE central sends
  Pairing Random (code 0x04) directly with no initiator Confirm, then DHKey
  Check (code 0x0d). Requiring peer Confirm would break the real NimBLE peer.
  Conditional verification remains for peers that do send Confirm.

Tests: 471 passed, check ok, 0 lint findings with merged compiler
`/tmp/blood-dev-v29-rv64` + store `/tmp/stdstore-v29-rv64`.

Hardware evidence (C6 `/dev/cu.usbmodem3101`, final image SHA-256
`59eeec281353e8c27b14332e36674668b32e82f01dadf14b74c04196df17e6a5`):
`ble pair ok=1 backend=adv-listen connect_req=1 pairs=1`; C6
`stage=9 paired=1 err=0 smp=4 smp_code=13`; S3 NimBLE central
`encryption change event; status=0`, `Service discovery complete; status=0`,
and GATT 0xAA00 value read/write + status read all `status=0`; 60 s reboot
gate clean (1967 bytes, `phy_init=1 status=1 flags=26269352`, no panic/WDT/backtrace).
