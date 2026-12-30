# Architecture review 43: PHY I2C host helper ROM ports

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low note: hostid doc
comment listed 0x66/0x6a instead of 0x63/0x67/0x6b for mask 0x223; fixed to
match code/tests/ROM. Host-id low-byte truncation documented as ROM zext.b.
Tables extracted from libphy phy_i2c.o .rodata.CSWTCH.62/.63.

Changes:
- `phy_i2c.blood`: pure-Blood `phy_get_i2c_hostid`, `phy_get_i2c_read_mask`,
  `phy_get_i2c_mst0_mask` with 13-entry read/MST0 mask tables and tests.

Evidence:
- `blood-dev-new test --frozen`: 51/51 passed; check ok; lint 0 findings.
