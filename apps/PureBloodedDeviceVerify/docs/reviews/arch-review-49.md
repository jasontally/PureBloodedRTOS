# Architecture review 49: DeviceVerify Thread self-test wiring (boot + UART)

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of:
- `apps/PureBloodedDeviceVerify/thread_check.blood` (~132 lines): added
  `thread_probe_config()` (channel 15, PAN 0x1234, ext addr ...01) for the
  C6 radio probe; self-test and probe unchanged except docs.
- `apps/PureBloodedDeviceVerify/main.blood` Thread-only changes (WPA2-PSK WIP
  excluded/out of scope): UART `Z` kind 6 runs `thread_attach_self_test` and
  prints `ack thread ok=0|1`; UART `R` kind 7 runs
  `thread_c6_radio_probe(thread_probe_config())` only when boot full-PHY
  calibration succeeded (`ack thread_radio ok=0 phy_fallback=1` otherwise);
  boot flow prints `thread_attach=0|1` after `ble_ll`; help text updated;
  parser strictness tests for `Z`/`R` and malformed forms.

Final verdict: APPROVE (initial APPROVE WITH NOTES with one Medium: `R` could
run after PHY fallback; fixed by `phy_calibrated` flag derived from `phy_init`
and passed to `handle_uart_command`, reviewer confirmed APPROVE).
No blocker/high/medium findings open.

Accepted low/info notes: `R` is an idle-bench command and must not run during an
active BLE/Wi-Fi session (documented in code); radio probe is a presence gate on
first completed ED sample, not link-quality measurement; boot `thread_attach`
is pure simulation diagnostic and does not gate boot.

Hardware evidence (final build, C6 `/dev/cu.usbmodem3101`, image SHA-256
`b7f0ab4bc13855eeaab911dc4fad7b14d8f23e5f07a421853d0b7b869d0c1837`, flashed at
`0x100000`):
`thread_attach=1`, `ack thread ok=1`, `ack thread_radio ok=1 us=16560`,
`ack status ...`; 60 s capture 1961 bytes, sent Z/R/S, 0 reopen, no
panic/WDT/backtrace. Boot: `sim_mic ok=1`, `sim_touch ok=1`, `silent=1`,
`lp_core=1`, `ble_mac_tx=1`, `ble_ll=1`.

Author validation: blood check ok, blood lint 0 findings, blood test 463 passed;
target `purebloodeddeviceverify.main` builds for riscv32imac.
