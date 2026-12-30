# Architecture review 122: C6 set_rx_gain_cal_dc_new

Two fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`)
reviewed `phy_rx_dc_cal.blood` in overlapping chunks against
docs/reviews/c6-rx-dc-cal-evidence.txt (verbatim libphy
set_rx_gain_cal_dc_new + appended rodata dump, ROM chip_v7_set_chan_ana /
libphy ram_pbus_xpd_rx_on / rxdc_est_min_new / ram_iq_est_enable global
reads).

Chunk A first review CHANGES REQUESTED:
- HIGH initial buf32/buf40 were [256,1]; 0x01000100 little-endian halfwords are
  both 0x0100 => fixed to [256,256] and docs updated.
- HIGH second special pbus1step call mode must be 1 (0x26c li a1,1) => fixed.
- MEDIUM provenance and rodata array values not in evidence => appended
  .rodata dump, ROM chip_v7_set_chan_ana +0x4F read, ram_pbus_xpd_rx_on +2
  read, rxdc_est_min_new +1A2/+1A4 reads, ram_iq_est_enable +1A2 writes; docs
  updated. Chunk A re-review APPROVE WITH NOTES; remaining MEDIUM was doc
  conflating vendor a4=sp+31 flag pointer with Blood explicit param_1a4
  phy_param global boundary; doc fixed to explain both, rodata names aligned.
  Doc-delta fresh review APPROVE WITH NOTES (low note cites call jalr
  addresses 0x184/0x268/0x27c vs setup addresses; substance correct).

Chunk B first review APPROVE WITH NOTES low: test3 only endpoints of s11 and
mock drops writes to read-only IQ data regs/0x914. Fixed test3 loop over all 8
pairs; expectations updated for [256,256] and second special mode1
(status_checks 19). Chunk B re-review APPROVE WITH NOTES; low notes test2
endpoints only and hard-coded 0x600A0914 address remain as coverage/style
notes.

New file `phy_rx_dc_cal.blood`:
- `c6_rom_set_rx_gain_cal_dc_new(a0,a1,s11_in,s9_in,s3_in,param_2,param_4f,
  param_1a2_in,param_1a4,delay_us,max_polls) -> Option<RxGainCalDcResult>`
- RxDcCalMock and three mode-path tests.
- Evidence docs/reviews/c6-rx-dc-cal-evidence.txt.

Evidence: `blood check .` ok; `blood lint .` 0 findings; `blood test .` 141
passed, 0 failed.
