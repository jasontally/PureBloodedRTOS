# Architecture review 78: C6 TX DC calibration

Fresh Claude Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_txdc_cal.blood` against verbatim libphy `txdc_cal_new` disassembly:
first pass CHANGES REQUESTED (HIGH: loop cleared bit1 not bit0; HIGH: branch
tested bit16 not bit28; MEDIUM test expectation). Fixed loop sequence to
OR2 -> clear bit0 (&0xFFFFFFFE) -> OR1; branch mask to 0x10000000; two-write
cleanup clear bit1 then bit0; test expectations [0x1FF,0x1FF] for bit22-only,
[0,0x1FF] for 0x20410000, [0x1FF,0] for 0x10410000. Delta re-review
APPROVE WITH NOTES, no blocker/high/medium findings; covers all reference
steps (initial force tests, DCO words 0x100, set_txclk, tone steps, 12
iterations, bit22 poll, signed candidate updates/clamps, step sequence,
accumulation idx>7, averages, final force tests, cleanup, return order).
Notes: mock tests not re-read in final delta (checked earlier unchanged);
helper bodies outside scope.

New file `phy_txdc_cal.blood`:
- `c6_rom_txdc_cal_new(delay,max_polls) -> Option<[u16;4]>`: full 12-step TX
  DC search; returns [avg_s2,avg_s0,0x100,0x100]; None on bounded timeout
  with cleanup (Blood addition).
- TxdcMock and tests (99 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 99
passed, 0 failed.
