# Architecture review 53: DeviceVerify Wi-Fi input space character

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5@low`) review of
`apps/PureBloodedDeviceVerify/verify.blood`: `CHARSET` appends a space
character (length 66, index 65 is ' '), enabling SSIDs with spaces; wifi input
test asserts charset length/space byte.

Final verdict: APPROVE WITH NOTES; no blocker/high/medium findings.

Verified: MAX_CRED 24 matches [u8;24] field arrays; add checks len < MAX_CRED
before write; del checks >0; prev/next use CHARSET.len() (prev wraps 0->65
space, next modulo); render.blood picker uses `% CHARSET.len()` and byte();
no test/source hardcodes 65; existing 'b' index 1 test unchanged; SSID bytes
pass raw to wifi builders. Low style note (trailing space after assert) fixed.

Author validation: blood check ok, blood lint 0 findings, blood test 468 passed.
