# Architecture review 37: DeviceVerify BLE chain-listen init and address fix

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`apps/PureBloodedDeviceVerify/main.blood` (lines 1-230) and `ble.blood`
(lines 1-40, 120-153).

Verdict: APPROVE WITH NOTES.
Findings:
- Low: stale "public address" header comment in ble.blood (fixed to static
  random address).
- Low: stale `mac8` comment in main.blood (fixed to static-random address).
- Note: 1200-event connectable sweep worst-case wall time is long; C6 WDT is
  disabled by board init and no WDT occurred on the device run; entry stops on
  first CONNECT_IND.
- Note: reset plus `c6_bt_bb_v2_init` sequence relies on author hardware
  evidence; S3 central captured CONNECT_IND.

Changes: `ble_radio_prepare` resets baseband/MAC then calls
`c6_bt_bb_v2_init` without the raw four writes/rfpll_set_freq; pair sweep
window 1200 events; ADV_IND wire bytes fixed to valid static-random address
C6:00:00:00:00:06 (`06 00 00 00 00 C6`) with tests updated. Author validation:
`blood check .` ok, `blood lint .` 0 findings, `blood test .` 416 passed.
Hardware image sha256 d0da348671de518289983c0e7f0c4fb516d5c6a3d203e9d04962ea1fca1e3938;
60 s reboot gate passed; boot capture bytes=2008 all green (mp3_pcm=1
mp3_stereo=1 lp_core=1 ble_mac_tx=1 ble_ll=1, no panic/WDT/backtrace).
S3 central evidence: `ble connind found=1 backend=adv-listen events=6
scans=4 connect_req=1`; S3 log peer_addr_type=1, connect initiated.
