# drivers architecture review 2

Reviewer: opencode-go/claude-haiku-5-5#low (independent review subagent)
Scope: additive I2S streaming API (`drivers/i2s.blood`: `i2s_dma_buffer`,
`I2s.write_tx`, `I2s.wait_tx`, `I2s_TX_WAIT_POLLS`; `drivers_tests.blood`;
`docs/interface.md`).

## Round 1 verdict: CHANGES REQUESTED

| Severity | File:line | Finding | Resolution |
|---|---|---|---|
| Medium | `i2s.blood:492` | On `Timeout`, `write_tx` returned with GDMA still running on `buf.data_addr`, racing a caller reusing the region. | Added `i2s_stop_tx_raw(port)` (clear `TX_CONF` START, set GDMA out-link STOP bit 20, clear status) before `fail .Timeout`; `stop_tx` uses the same helper. Docs state the stop behavior. |
| Low | `i2s.blood:479-492` | 1,000,000-poll loop duplicated `wait_tx`. | Added `pub const I2S_TX_WAIT_POLLS` and private `i2s_wait_tx_raw`; both `write_tx` and `wait_tx` call it. |
| Low | `i2s.blood:19`, `docs/interface.md:109` | 12-byte descriptor wording could invite a 12-byte allocation. | Docs now say 12 bytes used, 16 bytes reserved by `i2s_dma_buffer`. |
| Low | `i2s.blood:478` | `write_tx` did not check `data_addr` alignment. | `i2s_validate_buf` checks `data_addr % 4 == 0`; `write_tx` calls it before writing data. |
| Low | `drivers_tests.blood:411-470` | Missing rejection and timeout tests. | Added empty/odd/oversized/misaligned/bad-port tests, `wait_tx(max_polls = 0)`, and a timeout path; timeout test also asserts TX START cleared and GDMA STOP set. |

## Round 2 verdict: APPROVE

All Round 1 findings verified resolved; no blocker/high/medium findings remain.
Optional Low note (assert stop registers after timeout) applied in the same pass.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedPlatform` with stable compiler 0.0.23:

- `blood check .` -> `ok: check`
- `blood lint drivers` -> `ok: 0 lint findings`
- `blood test drivers` -> `12 passed, 0 failed`
