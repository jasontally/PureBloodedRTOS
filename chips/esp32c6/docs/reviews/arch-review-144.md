# Architecture review 144: BLE connection TX queue and retransmission

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`chips/esp32c6/ble.blood` connection-event changes since 7bc16d5: tx_acked and
tx_new fields, prev_addr parameter, prev_acked selection, retransmit LLID
preservation, header patch, source TX_BUF_LO, prev-buffer word copy, TX END
wait.

Verdict: APPROVE WITH NOTES. No blocker/high/medium findings.
- Low: word copy rounds up to 32-bit words and can write <=3 pad bytes past
  PDU; current TX/RX/PREV slots (0x3900/0x3A00/0x3B00) have room.
- Low: word access requires 4-byte aligned buffers; app buffers satisfy it.
- Info: prev_acked matches c6_ble_conn_ack SN toggle; caller clears txq_pending
  only on tx_new; retransmit uses prev length and keeps queued payload.

Hardware evidence after change: image
a3d674e947269ad7f460c9d74d352183e6c39f913842eb99b88f162659c62eb0, 60 s gate
passed, boot capture green/no faults. S3 security central:
`ble conn events=24 heard=24 missed=0 tx=24 new=24 sn=1 nesn=0 ll=3 ll_op=20
smp=2 smp_code=3 drop=0`; S3 established connection and sent SMP Pairing
Request then Confirm without 0x3e.
