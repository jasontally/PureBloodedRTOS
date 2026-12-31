# Architecture review 143: C6 BLE peripheral connection-event loop

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`chips/esp32c6/ble.blood` lines 560-707 (end of file): c6_ble_now_us,
BleConnAck/c6_ble_conn_ack, test, c6_ble_conn_setup, c6_ble_wait_event_until,
BleConnEvent, c6_ble_conn_event.

Verdict: APPROVE WITH NOTES.
Findings:
- Low: unbounded `while now < open_us` spin. Fixed with a 5 s future-entry
  guard and 10M spin bound; returns unchanged event if not open.
- Note: chain LAST write timing after CRC-good must stay within 150 us answer
  gap; hardware run showed tx=24/24 and comment records this.
- Note: `while true` + trailing false is style-only.
- Note: only pure ack logic has a host test; radio sequencing is verified by
  hardware evidence (24/24 heard and transmitted, S3 stays connected then
  supervision timeout).

Author validation after fixes: `blood check .` ok, `blood lint .` 0 findings,
`blood test .` 417 passed. Hardware C6 image
acc74cc7de0120e111376d86774315d7a28f30d989ea3054a4a2df4989da778d, 60 s gate
passed, boot capture all green/no faults. S3 central run:
`ble connind found=1 ... access=784452806 interval=40 timeout=256 hop=7 sca=0`,
`ble conn events=24 heard=24 missed=0 tx=24 new=24 sn=1 nesn=0 rx_llid=1
rx_len=0`; S3 connected from 2340 ms to 6110 ms then supervision disconnect,
no 0x3e establishment error.
