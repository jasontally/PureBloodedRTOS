# Architecture review 87 — ESP32-S3 txcal_debuge_mode helper

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_tx_cal.blood 1-36 (full); chips/esp32s3/phy_tx_cal_tests.blood 1-103 (full).

## Verdict: APPROVE WITH NOTES

- Verified libphy flow: row index p[0x20C], gain bytes p[14+idx]/p[32+2*idx], enable TX clock, debug mode, xpd_tx_on status ignored, txbbgain_to_index selects DCO at 0x124+8*band, pbus_set_dco, en_pwdet.
- Test proves DCO row selection via final 6104=0x1110D and checks txclk/PWDET bits. Notes only on wording/scope; no code defect. No blocker/high/medium findings.

Gate verified in isolated worktree: check ok, 558 passed, 0 lint findings.
