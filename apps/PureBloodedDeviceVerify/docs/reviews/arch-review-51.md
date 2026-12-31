# Architecture review 51: DeviceVerify C6 Thread secure radio loop command

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) review of the
`apps/PureBloodedDeviceVerify/main.blood` `W` command wiring only (WPA2-PSK WIP
excluded/out of scope).

Final verdict: APPROVE WITH NOTES, then APPROVE WITH NOTES after follow-up; no
open blocker/high/medium findings.

Change: UART `W` kind 9 runs `esp32c6.c6_thread_attach_probe(thread_probe_config(),
key[0..15], 3000, 2_000_000)`, prints `ack thread_c6_loop ok=... frames_tx=
tx_ok= rx_frames= rx_accepted= timeouts= attempts= attached= us=`. `ok` is
`rs.attached` only (real peer attach); `frames_tx`/`tx_ok` report secure TX
without a peer. `phy_calibrated` guard rejects with
`ack thread_c6_loop ok=0 phy_fallback=1`; parser doc states R/W are idle-bench
commands that retune the radio and W blocks ~3 s. Parser/help/tests updated,
malformed `W 1` rejected.

Resolved during review:
- Medium: initial `ok` criterion was TX-only and could read as attached; fixed
  to `ok = rs.attached` and documented.
- Low: idle-bench/retune caveat moved into parser doc.

Accepted notes: bench operators must read frames_tx/tx_ok separately when no
peer is present; idle-bench caveat is documentation, not runtime enforcement.
The probe function is reviewed in chips/esp32c6/docs/reviews/arch-review-149.md.

Hardware evidence (final image SHA-256
`21f06b3337f365b9758a21d886b300ee8a6ce7e8c0439db8f6e92b028aa3c9c1`, C6
`/dev/cu.usbmodem3101`): boot `thread_attach=1`; commands W/V/S returned
`ack thread_c6_loop ok=0 frames_tx=3 tx_ok=3 rx_frames=0 rx_accepted=0
timeouts=2 attempts=3 attached=0 us=3007243`, `ack thread_loop ok=1`,
`ack status`; 65 s capture 2052 bytes, 0 reopen, no panic/WDT/backtrace.

Author validation: blood check ok, blood lint 0 findings, blood test 465 passed;
target purebloodeddeviceverify.main builds for riscv32imac.
