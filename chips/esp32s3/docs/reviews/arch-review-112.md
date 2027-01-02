# Architecture review 112 — ESP32-S3 txdc_cal_v70, rfcal_txiq, txiq_cal_init

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_tx_dc.blood 1-113 (full); chips/esp32s3/phy_tx_dc_tests.blood 1-117 (full); chips/esp32s3/phy_tx_cal.blood 269-387 (full new tail).

## Verdict: APPROVE WITH NOTES

- Verified txdc_cal_v70 two outer loops, 12 inner steps, force_test order (3/2), delay(2), E04C 0x113CF1/0x113CF3 sequence with upper-byte RMW, bounded bit24 wait, r1 bit31/r2 bit30 direction and 0..511 clamps, step schedule 124 -> (step>>1)+1 with 2->1, iter>=8 accumulation, (sum+2)>>2 average, final force_test order, little-endian storage of avg_a2 then avg_a5, and E04C restore.
- Verified rfcal_txiq order, cleanup paths, clamp/pack formula, final read|0x1000, and txiq_cal_init bit14 skip, gain seeding/clamping, and bit14 set.
- Traced test saturation cases (0x01, 0xC1, 0x41), timeout restore value, and short-buffer rejection.
- LOW notes accepted: arg5=128 confirmed from libphy txiq_cal_init call site (movi a13,128); step-decay intermediate test not yet added; bounded-timeout false return is documented intended divergence. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 593 passed, 0 lint findings.
