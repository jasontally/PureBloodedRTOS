# Architecture review 63: real-time/best-effort radio scheduler fairness

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of the
uncommitted `platform/radio/scheduler.blood` and `chips/esp32c6/coex.blood`
changes after commit c12ad2f: per-slot `SlotClass` RealTime/BestEffort and
`rt_mask`, scheduler class API, fair best-effort floor (`be_floor_until_us`)
after a real-time quantum expiry, separate `last_rt_slot` round-robin cursor,
tests for RT/BE preemption and two-RT-plus-BE fairness, C6 coex defaults all
three radios real-time with `c6_coex_set_real_time`/`is_real_time`, Wi-Fi RT
described as basic-rate-only and BE as the future high-rate hook.

Verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Low findings resolved:
- Removed the now-unused `scheduler_next` helper.
- Updated the doc: `quantum_us == 0` disables only the quantum-expiry path;
  real-time still preempts unprotected best-effort.
- `scheduler_switch` now clears `be_floor_until_us` on every switch, so a new
  best-effort slot never inherits a stale partial floor; the RT-expiry grant
  sets the fresh floor explicitly after the switch.
- Softened the coex comment: the current raw Wi-Fi TX path is fixed at legacy
  1 Mbps (rate code 0x02, no rate field set), not "rate 0".

Hardware evidence on final image SHA-256
`893a8064f06585231106caa1a6206545c7f27b64103679373023ec14bf7a8c13`:
`ack wifimode rt=0 rate=basic tx_rate_500k=2` / `rt=1 ...`;
`X` RT: ok=1 slices=24 wifi_ok=2 ble_tx=15 zb_tx=7 sched_sw=5 preempt=4
hw_fail=0; `X` BE Wi-Fi: ok=1 slices=24 wifi_ok=2 ble_tx=10 zb_tx=12
sched_sw=10 preempt=8 hw_fail=0; 60 s reboot gate clean (1960 bytes).
Host gate: check ok, 476 passed, 0 lint findings with
`/tmp/blood-dev-v29-final` + `/tmp/stdstore-v29-final`.
