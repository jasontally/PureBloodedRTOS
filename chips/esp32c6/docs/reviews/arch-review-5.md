# Architecture review 5: C6 I2S audio, APM filter setup, linker DMA window

Reviewers: two fresh Haiku 5.5 sessions (opencode-go/claude-haiku-5-5#low):
- `i2s.blood` + `drivers/i2s.blood` contract: APPROVE WITH NOTES.
- `security.blood`, `linker/esp32c6.ld`, `README.md`, `AGENTS.md`: APPROVE WITH NOTES.

Files read:
- `i2s.blood` lines 1-547, `drivers/i2s.blood` lines 1-160.
- `security.blood` lines 1-25, `linker/esp32c6.ld` lines 1-104,
  `README.md` lines 1-41, `AGENTS.md` line 1.
- ESP-IDF C6 headers checked by both reviewers for register offsets/bits.

Findings resolved:
- Medium `i2s.blood`: DMA descriptors/data now reject addresses outside C6
  internal SRAM (0x6009... not reachable by the 20-bit GDMA link field).
- Medium `i2s.blood`: `TX_CONF` is now latched with TX update after setting
  `SIG_LOOPBACK` during full-duplex setup.
- Low `security.blood`: removed tautological constant test; APM addresses are
  verified by the hardware DMA probe.
- Low `linker/esp32c6.ld`: added `ASSERT(__blood_heap_end == 0x4085A000)` to
  tie the reserved audio DMA base to `C6_AUDIO_DMA_BASE`.
- Nit `i2s.blood`: renamed `CONF_RX_PCM_CONF` to `CONF_RX_PCM_CONF_LSB`.
- Repeated RX capture fixed during hardware probing: `start_rx` resets RX and
  FIFO and re-latches update/start, so each capture succeeds after `stop_rx`.

Checks on Blood 0.0.26 fork:
- `blood-dev test`: listed=0 picked=11 executed=4 passed=11 failed=0 refused=0.
- `blood-dev check`: ok; `blood-dev lint`: 0 findings.

Hardware (ESP32-C6) audio probe:
`board init ok`, `tx_chunks=8 tx_ok=1`, `vol_ok=1 amp_ok=1`, `cap1=1 cap2=1`,
`peak=141 nonzero=1018 sumsq=1648785 diff=1015` for two full 2046-sample
microphone captures; silent by default (volume 0, PA off).

Post-review hardware follow-up: initial RX completion used the reset-default
`RX_EOF_NUM=64`, truncating captures. `c6_i2s_rx_eof_num(nbytes) = nbytes - 1`
was verified on hardware (4092-byte request -> full buffer, RX_EOF_NUM=4091);
fresh review of the fix: APPROVE WITH NOTES (no blockers/high/medium).
`drivers.I2S_MAX_DMA_BYTES` is 4092, matching the 2046-sample cap.
