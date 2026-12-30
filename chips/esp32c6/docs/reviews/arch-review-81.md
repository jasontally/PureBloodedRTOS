# Architecture review 81: C6 rfcal_txcap_loop

Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`) of
`phy_txcap_loop.blood` against verbatim libphy `rfcal_txcap_loop`
disassembly. First pass CHANGES REQUESTED (MEDIUM: Blood initialized best_b
to 0 while ROM stores the pass start value 7/13 into out[pass] and writes it
when no candidate has strictly positive power; LOW: duplicated sign8 helper,
wrapper host argument unchecked, output power field unchecked, selection test
coverage). Fixed: best_b = val.to_u8() at pass start; shared `c6_phy_sign8`
exported from `phy_txiq_init.blood` and used by both files; documented block
0x6B/reg 2 mapping to the reviewed Blood wrapper and host-id master selection;
confirmed DcIqEstimate.power is the third output field. Delta APPROVE WITH
NOTES; low test title renamed to match fallback coverage; selection-path
coverage remains a low test gap (r490=0 fallback only). Reviewer did not
re-run final validation; author ran check ok, lint 0, 102 passed.

New file `phy_txcap_loop.blood`:
- `c6_rom_rfcal_txcap_loop(ref_a,ref_b,delay,max_polls) -> Option<[u8;2]>`:
  pass0 values 7..0 step1 field [3:0], pass1 values 13..1 step2 field [7:4];
  each candidate i2c_writeReg_Mask block 0x6B reg2, dc_iq_est_high(2048),
  signed low16 power, strict > keep, best written after pass; best_b starts
  pass start value (ROM fallback); None on I2C/estimator bounded failure.
- TxcapLoopMock and fallback test (expected final command 0x05D0026B).
- `c6_phy_sign8` shared helper added to `phy_txiq_init.blood`.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 102
passed, 0 failed.
