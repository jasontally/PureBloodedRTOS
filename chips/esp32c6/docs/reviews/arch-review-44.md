# Architecture review 44: PHY analog I2C read/write, master select, masked RMW

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) read
`phy_i2c.blood` lines 1-247: APPROVE WITH NOTES. No blocker/high/medium
findings. Low notes: `_ => 0` sentinel for always-master1 blocks is implicit
(bit 0 unused); the post-wait busy re-check in read is redundant but harmless;
width masks to 5 bits (inputs are 8-bit fields). Reviewer hand-verified command
words, mask math, master selection and timeout test. Author note: an earlier
probe used 0x50000000 instead of 0x05000000 (bit24 write control), caught by
hardware readback and fixed before the reviewed state.

Changes:
- `phy_i2c.blood`: pure-Blood analog I2C master access for C6:
  - `phy_i2c_mst_for_block(block, conf2)` matching IDF regi2c_enable_block
    (BBPLL 0x66 bit9, BIAS 0x6a bit8, DIG 0x6d bit12, ULP 0x61 bit10,
    SAR 0x69 bit11; bit=1 -> master0, bit=0 -> master1; other blocks master1).
  - `phy_i2c_host_reg_addr`, `phy_i2c_read_cmd` (0x04000000),
    `phy_i2c_write_cmd` (0x05000000, bit24 write control), `phy_i2c_mask_value`.
  - `c6_phy_i2c_wait_ready` bounded poll on busy bit 25 at 0x600AF800/4.
  - `c6_phy_i2c_read_reg` (writes ~read_mask to 0x600AF81C, polls, returns
    bits 16..23), `c6_phy_i2c_write_reg`, and masked read/write wrappers.
  - Fake Mmio test covers read/write commands, master1 routing, masked RMW and
    busy timeout.

Evidence:
- `blood-dev-new test --frozen`: 53/53 passed; check ok; lint 0 findings.
- Hardware probe after c6_modem_phy_enable (pure-Blood driver):
  `bias0=119 bbpll0=24 bb2=42` (matches raw master1 register reads);
  `sar0_old=0 wr=1 rb=119` (write 0x77 readback 0x77);
  `restore=1 rb2=0`; masked write bits7..4=0xA -> `maskread=10`;
  final restore -> `rb3=0`; panic=0.
