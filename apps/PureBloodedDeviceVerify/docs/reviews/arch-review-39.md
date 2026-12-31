# Architecture review 39: DeviceVerify LL responses and SMP Pairing Response

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) reviewed
`apps/PureBloodedDeviceVerify/main.blood` lines 1-280 (BLE_PREV_BUF_ADDR,
ble_conn_run TX queue, LL feature/version/length handling, L2CAP/SMP dispatch,
SMP Pairing Request response, counters) and `ble_ll.blood` lines 100-169,
330-364 (build_smp_pairing_rsp_l2cap and test).

Verdict: APPROVE WITH NOTES.
- Medium note: requests were silently dropped while a response was queued.
  Fixed with `dropped` counter and `drop=` output; FIFO upgrade remains future.
- Low checks passed: Pairing Response layout (L2CAP len 7 CID 0x0006, code 2,
  NoInputNoOutput, auth 0, max key 16, no key distribution), feature bitmap
  0x21 (LE Encryption + Data Length Extension), buffer layout no overlap.
- Info: plain let reassignments consistent with file.

Author validation: check ok, lint 0 findings, root tests 418 passed. Image
a3d674e947269ad7f460c9d74d352183e6c39f913842eb99b88f162659c62eb0; 60 s gate
passed; boot capture bytes=2009 green/no faults. S3 security central run:
`ll=3 ll_op=20 smp=2 smp_code=3 drop=0` plus `ble pair ok=0 ... connect_req=1`;
S3 connection established and Pairing Confirm received; crypto/confirm-random/
STK/encryption to Paired remain next.
