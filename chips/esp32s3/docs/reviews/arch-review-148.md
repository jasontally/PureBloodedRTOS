# Architecture review 148 — ESP32-S3 bb_init orchestration

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) plus re-review of test/doc fixes.

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_bb_init.blood 1-59 (EOF); chips/esp32s3/phy_rx_dco_tests.blood 597-625.

## Verdict: APPROVE WITH NOTES (after MEDIUM resolution)

- Verified bb_init step order, guarded bits16/19 pbus/txdc steps, pwdet/txcap/freq/power/TX calibration sequence, tsens/rx table/saturation/gain table/phy reg init/11b/seed/AGC/2448m/noise floor/channel11/final wifi-enable path, and test expectations.
- MEDIUM test-coverage note fixed: main test asserts p[0x124] nonzero and bits16/19 set; new skip test initializes both bits and asserts p[0x124]==0. LOW notes fixed: docs bits16/19 and p[0x2A7], helper get8 usage. No blocker/high/medium findings remain.

Gate verified in isolated worktree: check ok, 669 passed, 0 lint findings.
