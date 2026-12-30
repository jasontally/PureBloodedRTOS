# Architecture review 66: C6 temperature-sensor readout chain

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_tsens_temp.blood` against verbatim libphy phy_tsens.o disassembly
(`tsens_dac_to_index`, `tsens_dac_cal_new`, `ram_tsens_temp_read_new`,
`tsens_temp_read_new`), ROM `tsens_code_read`/`code_to_temp`, and the
30-byte `.rodata.phy_tsens_attribute` table: first pass APPROVE WITH NOTES
with four low notes. Fixed: dac_to_index no longer masks standalone and read
path masks raw I2C byte `& 0xF` like ROM; invalid index fallback documented;
code_to_temp sign-extends low 16 bits before -200 clamp (test -100000 ->
21516); added mock `fail_write` and dac_cal_new write-failure test. Delta
review APPROVE WITH NOTES, then remaining lines 271-275 read and APPROVE.
Notes recorded (out of scope, previously reviewed elsewhere): phy_i2c helper
internals/constants and std.sig semantics of wrapping_add/to_i32/to_u32 and
signed `/`.

New file `phy_tsens_temp.blood`:
- `TsensAttr` + `c6_tsens_attr`: five entries decoded from vendor table
  (bias/dac/min/max; index 0..4).
- `c6_tsens_dac_to_index`: 5->0, 7->1, 15->2, 11->3, 10->4; invalid -> None
  (stricter than ROM OOB index 5).
- `c6_rom_code_to_temp`: wrapping code*44 + bias*(-2788); >27151 -> 250;
  add -2052; signed /100; sign-extend low16; clamp below -200; sign-extend.
- `c6_tsens_code_read`: 0x6000E058 low byte.
- `c6_tsens_dac_cal_new`: table window DAC or fallback 99/79/-9/-29 ->
  5/7/15/10/11; writes block 0x69 reg 6 field [3:0]; None on I2C failure.
- `c6_tsens_set_range`: calls dac_cal_new with explicit index.
- `c6_tsens_temp_read_new`: reads 0x69 reg6 low nibble for index, code from
  0x6000E058, bias table conversion, DAC calibration; returns
  `TsensReading { temp, index, dac }` or None on invalid code/I2C failure.
- `TsensMock` Mmio mock and tests (85 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 85
passed, 0 failed.
