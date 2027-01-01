# Architecture review 68 — ESP32-S3 phy_set_tx_seed and rfrx_sat_rst

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), one per file.

Files read: chips/esp32s3/phy_api.blood 1-45 (full); chips/esp32s3/phy_rx_cal.blood 1-80 (full); skill SKILL.md 1-200.

## Verdict: APPROVE WITH NOTES

- phy_api.blood: APPROVE WITH NOTES. Verified set_tx_seed mask/OR and vectors; note added upper-bit preservation test (old 0x80, value 0 -> 0x80; bit7 is above the 7-bit value field). Notes only.
- phy_rx_cal.blood: APPROVE WITH NOTES. Verified C068 write order, C05C enable/disable RMW sequences and all three expected vectors (FFF80800, 2EF00400, D3380800), mock guard. Notes only. No blocker/high/medium findings.

Gate verified in isolated worktree at HEAD+this change: check ok, 540 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
