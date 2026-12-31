# Architecture review 142: BTBB/BT AGC init fixes for chain RX

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed changed
`chips/esp32c6/rf.blood` hunks (ranges 319-348, 455-474, 965-984, 1075-1329,
1383-1437, 1745-1780) for the BTBB/BT AGC helper corrections.

Verdict: APPROVE WITH NOTES.
Findings:
- Medium: `c6_bt_bb_tx_cca_period_s1` subtracted 0x200 after masking, so a0=5
  could OR 0xFFFFFE00 into unrelated bits. Fixed to match vendor order:
  subtract then mask (`((((a0 + 0x1FFFFFFB) << 12).wrapping_sub(0x200)) &
  0x000FFE00)`), with test `s1(0, 5) == 0x000FFE00`.
- Note: `c6_bt_bb_tx_cca_period_s0` mask 0x800FFFFF checked against the
  libbtbb.a disassembly in this change (and/or outside reviewer scope).
- Note: vendor register matches were checked by the author against the
  ESP-IDF ESP32-C6 libbtbb.a RISC-V disassembly; reviewer re-derived the
  arithmetic and test vectors.
Low comments fixed: no new behavior.

Corrections summary: bt_agc_target_s5 constant/ s7/s9 masks, detect DET1/DET5
s6 split and s11 mask, phy_tx_paon_stage5, rx_set s1/s2/s3/s7/s10/s14,
0x600A4C24 bit31 clear and 0x600A204C bit2 set, gain max 0x47, cca_period
s0/s1, 0x600A08FC mask, correlator s16 OR. Author validation after fixes:
`blood check .` ok, `blood lint .` 0 findings, `blood test .` 416 passed.
Hardware C6 with ESP32-S3 central: `ble connind found=1 backend=adv-listen
events=6 scans=4 init=58:42:96:187:199:132 access=717344202 interval=40
timeout=256 hop=8 sca=0`, `ble pair ok=0 backend=adv-listen connect_req=1`.
Image sha256 d0da348671de518289983c0e7f0c4fb516d5c6a3d203e9d04962ea1fca1e3938;
60 s reboot gate passed; boot capture all self-tests green, no panic/WDT.
