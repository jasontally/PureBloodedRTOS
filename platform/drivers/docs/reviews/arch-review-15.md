# Architecture review 15 — S3 I2S full-duplex RX/TX fixes

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`), chunk A.

Files read: platform/drivers/i2s.blood 1-731.

## Verdict: APPROVE WITH NOTES

- MEDIUM i2s.blood:605 — register read before clock enable. Fixed: clock enable first.
- MEDIUM i2s.blood:605-611 — reset guard used nonzero REG_TX_CONF instead of TX_CONF.START. Fixed: checks CONF_START after configure_tx.
- Checked correct: `i2s_read_i16` word addressing/sign extension; `start_rx` arms GDMA before setting `RX_CONF.START`, enabling repeated captures.

No open findings. Hardware validation: repeated microphone capture ok=1 before and after tone playback; tone playback ok=1 silent_restored=1.
