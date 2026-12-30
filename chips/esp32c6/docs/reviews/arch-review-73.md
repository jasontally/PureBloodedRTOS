# Architecture review 73: C6 DC/IQ sample guard hardening

Fresh Claude Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`) of the
follow-up delta in `phy_dc_iq_est.blood`: guard changed to reject
`samples >= 0xFFFFFFFE` before enable (covers 0xFFFFFFFF samples+1 wrap to
zero and 0xFFFFFFFE denom=-1 MIN/-1 trap), doc updated, test added for both
extreme values. Verdict APPROVE WITH NOTES (note only: 0xFFFFFFFE now returns
None as intended). Check ok, lint 0, test 94 passed.

Validation: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 94
passed, 0 failed.
