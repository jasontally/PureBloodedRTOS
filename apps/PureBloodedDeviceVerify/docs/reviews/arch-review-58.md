# Architecture review 58: C6 BLE LL connection fixes

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`chips/esp32c6/ble.blood` and `apps/PureBloodedDeviceVerify/main.blood` changes:
`c6_ble_conn_event` takes `tx_md` and sets the LL header MD bit (bit 4),
preserving MD on retransmissions; idle post-encryption empty PDUs are sent as
unencrypted LLID 1 length 0 without consuming the TX packet counter (removed
4-byte MIC empty PDU generation); SC responder Confirm queued after PublicKey
via `txq_stage_after == 5`; connection event budget 600; advertising listen
RX poll window 100_000; SC response outbox; clear `sc_active` on overflow.

Final verdict: APPROVE WITH NOTES. No open blocker/high/medium findings.

Verified: `tx_md` computed after `frag_len`; retransmission preserves MD from
the previous buffer; header mask preserves other bits; TX counter increments
only on new encrypted fragments; encrypted RX decrypts only length>0 data
PDUs and idle empty PDUs do not consume the counter; SC response queue does
not overwrite pending TX.

Open low/note items:
- The stage-5 SC Confirm queueing branch has no host-level test; hardware
  covers the happy path.
- The BLE empty-PDU behaviour (unencrypted LLID1 len0, no counter) was
  verified against NimBLE controller source and hardware; a future spec
  citation/comment would be useful.

Hardware evidence (C6 `/dev/cu.usbmodem3101`, final image SHA-256
`59eeec281353e8c27b14332e36674668b32e82f01dadf14b74c04196df17e6a5`):
LE SC pairing + encryption + GATT discovery/read/write succeeded with the
NimBLE central; 60 s reboot gate clean (no panic/WDT/backtrace).

Host gate: check ok, 471 passed, 0 lint findings (merged compiler
`/tmp/blood-dev-v29-rv64` + `/tmp/stdstore-v29-rv64`).
