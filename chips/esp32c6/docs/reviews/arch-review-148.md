# Architecture review 148: ESP32-C6 IEEE 802.15.4 radio/MAC driver

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviews of
`chips/esp32c6/ieee802154.blood` (complete, ~406 lines) and the 802.15.4
clock/reset additions in `chips/esp32c6/modem_clock.blood` (lines ~160-217).

Final verdict: APPROVE WITH NOTES. No blocker/high findings open.

Resolved during review:
- Medium: pure helper coverage added for TX word packing/FCS placeholders, RX
  PSDU/RSSI/LQI parsing and malformed/truncated frames, TX broadcast/ACK/abort
  event transitions, and ED RSSI sign decoding; MMIO paths call these helpers.
- Medium follow-up (final): `c6_zb_rx_poll` now re-arms RX after a malformed or
  undersized frame as well as after RX_ABORT, so polling reception continues.
- Low: magic PTI/ED values named and documented; CCA threshold corrected to the
  signed -75 dBm IDF default encoding 0xB5; DMA window bound assertion added;
  malformed-RX behavior documented; clock/reset bit positions checked against
  `modem_syscon_struct.h` and the C6 `reset_zbmac_apb` no-op helper; spelling of
  `auto_enhack` confirmed against the IDF struct.

Hardware evidence (C6, temporary probe app): after full PHY calibration,
`zb_init=1`, `zb_ed=1 rssi=152`, `zb_tx1=1`, `zb_tx2=1`; conf
coex_arb_delay=0 was measured to cause ED_COEX_REJECT/TX_COEX_BREAK and delay=8
fixed it. 60 s gate capture: 4756 bytes, 22 alive lines, no panic/WDT/backtrace.
RX/ACK with a real peer remains unverified because the ESP32-S3 peer is
unresponsive; RX/ACK paths follow the IDF register flow and host tests.

Author validation: blood check ok, blood lint 0 findings, blood test 448 passed.
