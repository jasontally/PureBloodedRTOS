# Architecture review 48: DeviceVerify Thread self-test and C6 radio probe

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) review of
`apps/PureBloodedDeviceVerify/thread_check.blood` (~119 lines):
`thread_attach_self_test` over net.thread service secure MAC/6LoWPAN
fragmentation/neighbor replay/MLE attach, and `thread_c6_radio_probe` C6 Thread
adapter radio init + ED scan. Composed modules were reviewed in
arch-review-14 through 18.

Final verdict: APPROVE WITH NOTES. No blocker/high/medium findings open.

Resolved/accepted low notes:
- `thread_c6_radio_probe` accepts any completed ED sample as presence gate and
  documents the poll cap; caller full-PHY-calibration requirement documented.
- Test has no silent early pass; every failure returns false and host test
  asserts final boolean.
- Bounds/replay/attach/detach verified in host test; hardware path verified by
  C6 temporary probe after full PHY: `thread_selftest=1`, `phy=1 status=1`,
  `thread_radio_ed=1`; 60s capture 1613 bytes no panic/WDT/backtrace; restored
  AdaptiveDemo after probe.

Author validation: blood check ok, blood lint 0 findings, blood test 463 passed.
