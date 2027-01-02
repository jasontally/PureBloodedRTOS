# Architecture review 136 — ESP32-S3 IQ estimate helpers and rxdc_est_min

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/phy_rx_dc.blood 44-146 (EOF); chips/esp32s3/phy_rx_dc_tests.blood 34-164 (EOF).

## Verdict: APPROVE WITH NOTES

- Verified IQ estimator register masks/sequence, delay/poll behavior, dc_iq_est arithmetic and linear_to_db conversion, and rxdc_est_min retry/accept/fallback rules; tests hand-checked.
- Notes/low addressed: documented that enable poll timeout leaves C144 set (matches ROM observation point); removed stale scratch comments; asserted exact out[2] in rxdc test; added negative-difference linear clamp test; confirmed phy_param_default leaves p[0x2DA]=0. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 636 passed, 0 lint findings.
