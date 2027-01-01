# Architecture review 45 — ESP32-S3 freq_get_i2c_data and freq_i2c_data_write

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two rounds.

Files read: chips/esp32s3/phy_hw_freq.blood 1-361 (full); chips/esp32s3/phy_i2c.blood 90-106,190-216; chips/esp32s3/phy_param.blood 1-24,80-110; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

Round 1 INCOMPLETE only because I2C helper signatures and PhyParam layout were outside chunk; no defects in range.

Round 2 APPROVE WITH NOTES (no blocker/high/medium/low findings):
- Verified write_reg_mask args at line 56 (0x62,11,msb6,lsb6,1) sets bit6; line 63 (0x6B,1,msb3,lsb0,tx0&0xf) sets reg1 bits3:0; write_reg line 64 tx2 masked 8 bits.
- Verified `?? return false` matches existing reviewed pattern and check pass; helper read_reg returns Option<u32>.
- Verified row table 0..9 values/flag, val0/val1/val2 transforms, tx0=5/tx2=0x31, test expectations including ctrl 0x2800, E164=1, E0D8=0x01620063, E0DC=0x00630262.
- NOTE soc.Mmio and std.sync.Shared APIs were not read in chunk; covered by compiler check and existing reviewed mocks.

Gate verified in isolated worktree at HEAD+this change due main tree unrelated uncommitted apps/QemuRiscv32Probe workspace load failure: check ok, 515 passed, 0 lint findings. S3 image hash unchanged dc55c9d60e91dfd48f849b560fb8a25db781e1a06f66d7f125c1475dd80aa120 (released/hardware validated).
