# Architecture review 106: C6 chip_v7_set_chan_misc

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`phy_chan_misc.blood` lines 1-170 against
`docs/reviews/c6-chan-misc-evidence.txt` lines 1-61 (verbatim libphy
chip_v7_set_chan_misc) plus appending full wr_rx_gain_mem disassembly lines
62-430. First pass CHANGES REQUESTED: HIGH root index formula unsupported by
evidence -> appended wr disasm showing a6 saved/reloaded, addi -1/andi 254/slli1
offset, root0/root1 pointers; MEDIUM explicit globals note added. Delta
APPROVE WITH NOTES; MEDIUM root_words bounds guard added (channel contract 1..14,
out-of-range returns wr=None and skips wr writes; ROM behavior unverified),
global note extended to wr param_2/param_d4, guard tests channel0/15 and upper
valid channel14 added. Low doc de-dup fixed. Verified call order set_chan_reg,
wifi_set_tx_gain, wr_rx_gain_mem mode0 count p121+1 flag1 dco_pair/roots,
channel1 test values. Author validation: check ok, lint 0, 126 passed.

New file `phy_chan_misc.blood`:
- ChanMiscResult { chan_ok, wifi, wr:Option<u32> }
- ChanMiscInput struct explicit fields
- c6_rom_chip_v7_set_chan_misc(inp,delay,max_polls)
- ChanMiscMock and channel1/0/15/14 tests
- Evidence docs/reviews/c6-chan-misc-evidence.txt (now includes wr disasm)

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 126
passed, 0 failed.
