# Architecture review 123: C6 set_rx_gain_table

Two fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`)
reviewed `phy_rx_gain_init.blood` in chunks against
docs/reviews/c6-set-rx-gain-table-evidence.txt (verbatim libphy
set_rx_gain_table + .rodata dump + dc_new/wr_rx_gain_mem argument/alias notes).

Chunk A (source 1-136 + evidence 1-293) first review APPROVE WITH NOTES;
MEDIUM: None fallback on dc_new calls 1/2 overwrote state with zero arrays.
Fixed to match Some update / None ok=false leaving state unchanged. Re-review
APPROVE WITH NOTES; remaining MEDIUM asked to confirm calls1/2 do not read
zero input arrays. Focused fresh review of phy_rx_dc_cal.blood 1-189 +
phy_rx_gain_init 40-99 APPROVE WITH NOTES: call1(a0=0,a1=1) writes s11[0..13]
and reads no inputs; call2(a0=0,a1=0) special writes s9 from buf40 then loop
writes all s11[0..15], reads no input s11/s9; call3 reads updated aux_b/s9
and writes s3; zero inputs behaviorally equivalent. Note doc prompt mention
call2 arg st.roots (not zero) is correct no code change.

Chunk B (source 1-45 + 136-328) APPROVE WITH NOTES; low notes g0!=0 weak
assertion and mock drops writes to 0x914 (call chain reads only; also verified
by chunk A helper checks). Mock/test expectations traced: calibration path
47 status checks, counts 79/71, arrays [256,256], top2c 0x46004F00 (force gain
trig high bits), reg713c 76<<18, flag0x280, param_1a2/chan13; skip flag0x200
status0, top fix 0x00FF85FF, reg713c 0xFE140000, bt/iq writes.

New file `phy_rx_gain_init.blood`:
- `c6_rom_set_rx_gain_table(state_in, param_0, param_2, param_4f, param_10,
  param_1a4, param_d4, delay_us, max_polls) -> Option<RxGainTableState>`
- RxGainTableState and RxGainInitMock + calibration/skip tests.
- Evidence docs/reviews/c6-set-rx-gain-table-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 142
passed, 0 failed.
