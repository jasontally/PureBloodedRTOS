# Architecture review 9 — S3 DeviceVerify ULP-RISC-V wiring

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: apps/PureBloodedDeviceVerifyS3/main.blood 1-95, 300-380, 560-580; README.md full; lp_core_image.blood 1-12; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW README.md:17,46 — boot battery sample 8313 and UART A sample 8316 differed from final 8301/8298. Fixed: updated samples to 8301/8298.
- NOTE main.blood:56-77 — worst-case boot delay unmeasured. Recorded measured UART L time ~7.5 ms and stated boot check is bounded to two attempts; no unmeasured boot-time claim.
- INFO main.blood:64 — discarded wait_marker bool is fine because ok checks marker and counter advance.

Checked: LP_CORE_WORDS length 352 matches count and 1408 bytes; retry re-reads c1 each attempt and polls are bounded; UART L handler returns `ack lp ok=... counter=... us=...`; help lists lp; boot log matches README.

No open findings. Hardware final image boot and UART H/L/L/L/G/A verified; 42 status replies in 15 s; no panic/WDT/backtrace. Gate: check ok, 485 tests passed, 0 lint findings, esp32s3 build ok.
