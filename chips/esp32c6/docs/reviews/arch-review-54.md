# Architecture review 54: C6 frequency-table helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of the new
frequency-table helpers in `phy_freq_init.blood` lines 1-188 against verbatim
libphy `wr_rf_freq_mem_new` and ROM `get_freq_mem_param`/`get_freq_mem_addr`
disassembly: APPROVE WITH NOTES. No defect found.

Added to `phy_freq_init.blood`:
- `phy_get_freq_mem_param(a0, c8, cc)`: a0=0 returns `(c8&7)<<8`; a0=1
  returns `((cc>>26)&0xFF)|(((cc>>23)&7)<<8)`; other returns
  `low | stride<<8 | high<<16` with `low=(cc>>13)&0xFF`,
  `stride=(cc>>9)&15`, `high=(low+2*stride)&0xFF`.
- `phy_get_freq_mem_addr(base, stride, index, extra)`: 32-bit wrapping
  `base + index*stride + extra` truncated to 16 bits.
- `c6_phy_wr_rf_freq_mem_new(index, w0, w1, c8, cc)`: calls
  `get_freq_mem_param(2)`, writes w0 at base+index*stride and w1 at +3 with
  command 7 via `c6_phy_freq_i2c_mem_write_new`.
- Tests for all param branches, address wrap, and the two-write sequence.

Notes (low, fixed as comment/format only): doc `words[0..2]` -> `w0, w1`;
extra blank line removed. Medium note accepted as documented design: C8/CC
are passed by caller rather than read inside `get_freq_mem_param`, so callers
must read them at the same point in the sequence; tracked with the open
set_chan_freq_hw_init chain gap from arch-review-52.

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings; `blood test .`: 72
  passed, 0 failed.
- Source cross-check complete for the three new helpers against
  `/tmp/c6_ref_freqtable.txt`.
- Device remains on final DeviceVerify image with `ble_mac_tx=1`.
