# Architecture review 38: DeviceVerify BLE connection smoke test

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`apps/PureBloodedDeviceVerify/main.blood` lines 140-303: ble_conn_run (24
peripheral connection events, CRCs, state plan/done, listen window
2*wide+win_size*1250+40, TX/RX buffers, empty LLID 1 PDU, output line) and
CONNECT_IND timestamp capture/comment in ble_try_connectable.

Verdict: APPROVE WITH NOTES.
Findings:
- Low: silent return on TX buffer write failure. Fixed with
  `ble conn txbuf=0` log.
- Low: doc said "up to 24" while loop runs exactly 24. Fixed doc.
- Note: CONNECT_IND timestamp is read after adv_listen returns; added comment
  noting the +40 us listen slack covers this small unmeasured return latency.
- Note: TX header construction is in chip helper c6_ble_conn_event (verified
  in arch-review-143 and hardware rx/tx evidence).

Author validation: `blood check .` ok, `blood lint .` 0 findings, `blood test .`
417 passed. Hardware image acc74cc7...: `ble connind found=1 ... access=784452806
interval=40 timeout=256 hop=7 sca=0`, `ble conn events=24 heard=24 missed=0
tx=24 new=24 sn=1 nesn=0 rx_llid=1 rx_len=0`, `ble pair ok=0 backend=adv-listen
connect_req=1 pairs=0`; S3 stayed connected from 2340 ms to 6110 ms then
disconnected by supervision timeout. Pairing still stops before LL/SMP.
