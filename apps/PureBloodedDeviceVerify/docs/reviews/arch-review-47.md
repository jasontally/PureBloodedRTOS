# Architecture review 47: BLE loop wiring for LE SC SMP and ATT/GATT

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviews:
- `apps/PureBloodedDeviceVerify/ble_l2cap.blood` (complete, 54 lines)
- `apps/PureBloodedDeviceVerify/main.blood` lines 391-837 (`ble_conn_run`)
- `apps/PureBloodedDeviceVerify/ble_crypto.blood` lines 300-355 (CCM test)

Final verdicts: APPROVE WITH NOTES (all chunks). No blocker/high/medium findings
open.

Resolutions:
- High encrypted TX fragments could reach 31 bytes >27 LL limit and LENGTH_RSP
  advertised 251: encrypted plaintext capped at 23 (27 on air with MIC); LENGTH_RSP
  advertises 27 octets/328 us; RX keeps 27-byte cap.
- Medium sc_active stayed true after Failed/wrap failure: cleared so retried
  Pairing Request can reinitialize.
- Medium silent drops while txq_pending: dropped counter incremented on ATT,
  SMP and START_ENC_RSP paths; l2cap_wrap failure records dropped and smp_err.
- High encrypted empty PDU (4-byte MIC only) was rejected by raw_n<5: now
  raw_n>=4 accepted and decrypts into zero-length plaintext without error.
- Medium post-encryption empty TX PDU was sent as unencrypted length 0: now
  encrypted with AAD LLID1 to 4-byte MIC; tx_ctr increments for it.
- Low renamed shadowed sn to sc_n; SC Complete wrap failure sets smp_err;
  START_ENC_RSP while busy counted; accepted low notes: possible plaintext
  empty frame if CCM fails (smp_err set), asm_total >128 timeout note.
- Crypto test: added Node.js OpenSSL aes-128-ccm known-answer MIC da321e23 for
  empty plaintext key 00..0f nonce 00..0c AAD=1 and per-byte MIC tamper checks;
  fresh re-review approved (low note on let element mutation accepted, compiler
  accepts in this repo).

Other checks: L2CAP bounds/wrap/cid tests pass; ENC_REQ/RSP offsets; legacy
c1/s1 roles; asm reassembly bounds. Host validation: blood check ok, blood lint
0 findings, blood test 443 passed. Hardware S3 peer remains unresponsive; BLE
wiring is not hardware-tested yet. WPA2 WIP changes in main/wifi/chips were
left unstaged and are not part of this commit.
