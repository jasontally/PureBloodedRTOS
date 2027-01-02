# Architecture review 126 — ESP32-S3 wr_rx_gain_mem

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (full EOF); chips/esp32s3/phy_rx_gain.blood 1-121 (initial full review) and 28-48 (re-review after fix); chips/esp32s3/phy_tx_pwctrl_tests.blood 503-522.

## Verdict: APPROVE WITH NOTES (after MEDIUM fix)

- Initial review hand-verified table derivation, arg7/arg6 selection, packing wa/wb, channel 0x98, and C8 value; raised MEDIUM that q=a3/3 made table_a[2q] trap beyond 10 bytes at a3>=15.
- Root fix: ROM magic 0xAAAAAAAB muluh then srli2 is floor(a3/6), not /3; remainder a3-6q is 0..5. Re-review confirmed q=a3/6, remainder, and updated test vector (a3=8, q=1, table_a[2]=1, gain 0x0A, wa=0xFC140A0A, wb=0x02C0E11C, C8=0x0001980F).
- Re-review LOW note clarified: table_a is 10 bytes indexed by byte offset 2q; q=3 gives byte offset 6, still inside [0,10), so all a3 values 8..21 stay in bounds. No blocker/high/medium findings remain.

Gate verified in isolated worktree: check ok, 616 passed, 0 lint findings.
