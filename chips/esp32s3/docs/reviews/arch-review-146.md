# Architecture review 146 — ESP32-S3 set_rx_gain_table and wr_rx_gain_mem correction

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rx_gain.blood 1-115 and 260-366; chips/esp32s3/phy_rx_dco_tests.blood 520-552.

## Verdict: APPROVE WITH NOTES

- Verified wr_rx_gain_mem full-16-bit arg3==0 path, single-step arg4 mismatch increment, sum_b=69; set_rx_gain_table selection/caps/tables, both set_rf_freq_offset and set_rx_gain_param calls, wr_rx_gain_mem args, bit9 update, common register masks/ORs, and p2DA-gated replicated stores; test expectations consistent.
- LOW notes fixed: documented C02C field as bits14..8 keeping bit15; added p2DA nonzero replicated-store test (pD4=0x23232323, p2DC=0x19191919); added fail-closed q>=5 guard for arg3!=0 count>91 in wr_rx_gain_mem. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 663 passed, 0 lint findings.
