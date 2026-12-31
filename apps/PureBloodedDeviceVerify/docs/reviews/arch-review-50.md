# Architecture review 50: DeviceVerify Thread timer-loop command

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) review of:
- `apps/PureBloodedDeviceVerify/thread_check.blood` (~167 lines): added
  `thread_loop_smoke()` and host test.
- `apps/PureBloodedDeviceVerify/main.blood` Thread-loop-only changes (WPA2-PSK
  WIP excluded/out of scope): UART `V` kind 8 runs `thread_loop_smoke()` and
  prints `ack thread_loop ok=0|1`; parser doc/help updated; malformed `V 1`
  rejected in parser test.

Final verdict: APPROVE. No open blocker/high/medium findings.

Resolved during review:
- Low: smoke now captures the first challenge and asserts the retry challenge
  differs and is the fresh attempt-2 challenge; detach also checks
  `elapsed_ms == 0` with Idle.

Accepted info: advance(1000) expiry boundary cannot pass silently; handler is
pure simulation and does not require PHY calibration.

Hardware evidence (C6 `/dev/cu.usbmodem3101`, final DeviceVerify image SHA-256
`d2edaa6cc38ae22b814bc255fc8fe2be1c43b666e740df2aa9bc0467505f66dc`; earlier
post-review build `5e29475c...`): boot `thread_attach=1`; commands V/Z/R/S
returned `ack thread_loop ok=1`, `ack thread ok=1`, `ack thread_radio ok=1
us=16562`, `ack status`; 60 s capture 1993 bytes, 0 reopen, no
panic/WDT/backtrace. Boot also `silent=1`, `lp_core=1`, `ble_ll=1`.

Author validation: blood check ok, blood lint 0 findings, blood test 465 passed;
target `purebloodeddeviceverify.main` builds for riscv32imac.
