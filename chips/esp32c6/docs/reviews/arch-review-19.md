# Architecture review 19: PHY measurement and CCA counter primitives

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
First fresh pass returned INCOMPLETE because supplied line ranges missed the
actual constant/helper definitions; corrected ranges were reviewed in a
follow-up returning APPROVE WITH NOTES. No blocker/high findings. Low notes
(short-buffer silent no-op, two separate RSSI/noise reads) documented in code.
Reviewer checked mask/sign-extension arithmetic and tests by hand; base
constants were outside reviewed lines but are unchanged from prior reviews.

Changes:
- `rf.blood`: registers CCA_READ TOP+0x1C, NOISE_FLOOR_READ TOP+0x50,
  RSSI_READ TOP+0x6C, CCA_CNT0/1 BB+0x7C5C/7C60, CCA_CFG BB+0x7C58; pure
  helpers and wrappers for phy_get_cca, phy_get_noise_floor, phy_get_rssi,
  phy_get_cca_cnt, phy_set_cca_cnt; tests.

Evidence:
- `blood-dev-new test --frozen`: 28/28 passed; check ok; lint 0 findings.
