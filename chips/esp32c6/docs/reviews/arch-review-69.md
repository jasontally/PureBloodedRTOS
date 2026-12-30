# Architecture review 69: C6 power-detect/tone calibration chain

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`phy_pwdet_cal.blood` against verbatim libphy `ram_start_tx_tone_step` and
ROM `rom_pwdet_wait_idle`/`rom_pwdet_tone_start`/`rom_read_sar_dout`/
`get_tone_sar_dout`/`pwdet_ref_code`/`pwdet_code_cal` disassembly plus
phyFuns table slots: APPROVE WITH NOTES, no blocker/high/medium findings.
All register addresses, masks/shifts/order, bit18 tone, delay 1/2us, status
bits 27:24==7, SAR 8-word stride/mask, sum/count, 0/0x5555/0xAAAA ref
sequence, tone args (1,128,arg&0xFF,0,0,0), flags bit24 check/set and call
order matched; test arithmetic verified. Low notes recorded (non-blocking):
tone_start CFG1/CTRL0 bits not observable in mock, timeout paths untested,
unreachable trailing false after while true, bounded-wait/None deviations
documented. Unchecked in scope: Blood shift language semantics and
ram_txcal_debuge_mode/txcal_work_mode return values under mock (out of scope).

New file `phy_pwdet_cal.blood`:
- constants TONE_CFG3 (0x600A042C), PWDET_CTRL0 (0x0810), PWDET_STATUS
  (0x0814), TONE_DATA (0x0820), SAR_DOUT_BASE (0x0824).
- `c6_rom_ram_start_tx_tone_step(a0..a5)`: CFG0/CFG3/CFG1/CFG2 register math.
- `c6_rom_pwdet_wait_idle(max_polls) -> bool`: bounded status 27:24==7 wait.
- `c6_rom_pwdet_tone_start(delay_us,max_polls) -> bool`: set CFG1 bit18,
  delay 1us, CTRL0 bit0 toggle, delay 2us, wait idle, clear bit18.
- `c6_rom_read_sar_dout(mut buf:[u16;8])`: mask 0x1FFF from 8 regs.
- `c6_rom_get_tone_sar_dout(count,...) -> Option<u32>`: sum buf[1]/count;
  None on count 0 or tone timeout.
- `c6_rom_pwdet_ref_code(arg,...) -> Option<[u16;2]>`: tone step and
  0/0x5555/0xAAAA reads.
- `c6_rom_pwdet_code_cal(flags,param_12,dco_entry0,param_2,...) ->
  PwdetCalResult`: skip when flags bit24 set; else ram_txcal_debuge_mode,
  pwdet_ref_code(80), txcal_work_mode, flags|0x01000000.
- `PwdetCalMock` and tests (89 total workspace tests).

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 89
passed, 0 failed.
