# Architecture review 107: C6 chip_v7_set_chan

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_set_chan.blood` lines 1-193 against docs/reviews/c6-set-chan-evidence.txt
lines 1-151 (verbatim libphy chip_v7_set_chan), plus helper signatures and
selected helper bodies. Verdict APPROVE WITH NOTES; no high/medium findings.
Low notes: pow=1 passed to c6_rfpll_set_channel (unused because channel 1..14
takes switch path); chan14_mic_cfg/phy_11p_set explicit args correspond to ROM
globals and branches param_26/param_28 are not exercised by test (both zero);
0x11E arg1!=0 store not modeled and documented. Reviewer verified threshold
>2000 mhz2ieee, stores 0x11F/0x11C, full call order, freq double-conversion
identity, all 13 helper signatures, explicit field offsets, bool result.
Helper bodies and mock assertions outside scope; helpers reviewed in their own
records. Author validation: check ok, lint 0, 127 passed.

New file `phy_set_chan.blood`:
- `ChanSetInput { chan_or_freq, arg1, param_20, param_51, param_26, param_28,
  param_29, pp_e8, pp_e9, pp_ea, pp_24, pp_6, misc: ChanMiscInput }`
- `c6_rom_chip_v7_set_chan(inp,delay,max_polls) -> bool`
- SetChanMock and integration test (chan=1 path, pp7=1, param26/28=0).
- Evidence docs/reviews/c6-set-chan-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 127
passed, 0 failed.
