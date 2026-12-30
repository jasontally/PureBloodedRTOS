# Architecture review 71: C6 power/DC-IQ math helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_math.blood` against verbatim ROM `linear_to_db`/`get_fm_sar_dout`/
`get_power_db`/`get_dco_comp` disassembly, table bytes, and phyFuns slots:
first pass CHANGES REQUESTED (HIGH: docs described get_power_db/get_fm_sar_dout
ROM ABI incorrectly; LOW: linear_to_db called sign-extension clamping; LOW:
timeout wording not marked Blood addition). Fixed docs to state ROM output
pointer ABI/global refs vs explicit Blood refs/None timeout; reworded
linear_to_db; delta APPROVE with no findings. Reviewer re-ran validation with
correct target compiler/store: check ok, lint 0, test 93 passed.

New file `phy_math.blood`:
- `C6_PHY_LINEAR_TO_DB_TABLE` (16 tenths-dB fraction bytes).
- `c6_rom_linear_to_db(v,shift)`: shift adjustment, clz bit length,
  low-byte sign-extended magnitude (not clamped), 4-bit fraction,
  `mag*48 + table[idx]` sign16.
- `c6_rom_get_fm_sar_dout(ref_a,ref_b,delay,max_polls) -> Option<[i16;2]>`:
  tone read(2) then sar_sig_ref with explicit refs (Blood ABI deviation).
- `c6_rom_get_power_db(offset,ref_a,ref_b,delay,max_polls) -> Option<i32>`:
  fm pair -> linear_to_db(.,3) difference -> sign16(offset+db1-db2).
- `c6_rom_get_dco_comp(a0..a5) -> i32`: signed DC compensation math.
- MathMock and tests (linear values 0/4/48/175/28, dco 100/-1/50/50/6,
  fm 90/10, power 132; 93 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 93
passed, 0 failed.
