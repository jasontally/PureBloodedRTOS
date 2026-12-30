# Architecture review 134: C6 phy_param state and bb_init orchestration

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `phy_param.blood` lines 1-86 and `phy_bb_init.blood` lines 1-408 against
`docs/reviews/c6-bb-init-evidence.txt` (bb_init disassembly, `.data.phy_param`
initial image, field summary, `phy_reg_init` disassembly, wrapper mapping notes).

Chunk A (`phy_param.blood` 1-86, `phy_bb_init.blood` 1-250, evidence 1-186):
APPROVE WITH NOTES, no blocker/high/medium. Low notes: wrapper argument order
for txdc_cal_init_new/set_rx_gain_table/rxiq_cal_init needed confirmation.
Wrapper signatures were verified by the author (`phy_txdc_init`,
`phy_pwdet_cal`, `phy_txcap_init`, `phy_pwrctrl_init`, `phy_txdc_pwdet_init`,
`phy_txiq_init`, `phy_bt_gain_wrap`, `phy_rxiq_cal_init`, `phy_rx_gain_init`,
`phy_set_chan`) and mapping notes were appended to evidence lines 257-260;
chunk B re-review checked those.

Chunk B first pass (phy_bb_init 245-406, phy_param 1-86, evidence 1-186):
CHANGES REQUESTED MEDIUM at `phy_bb_init.blood:257`: `c6_phy_reg_init(p121,p120)`
looked disconnected from bb_init disassembly (no caller register setup).
Fix: documented at the call that vendor `phy_reg_init` takes no arguments and
reads `phy_param+0x120/+0x121` itself; appended verbatim `phy_reg_init` .iram1
disassembly (evidence lines 187-256) showing `lbu 289/288` into
`agc_reg_init_new`. Fresh chunk B re-review: APPROVE WITH NOTES, prior medium
resolved; no blocker/high/medium. Low: `chip_v7_set_chan` failure returns None
while vendor ignores return (documented fail-closed divergence). Notes:
0x11C/0x11E/0x11F writes come from reviewed callees (`chip_v7_set_chan`,
`chip_v7_set_chan_ana`), clk1 bit1 clear comes from `phy_wifi_enable_set(false)`,
and additional field offsets are covered by reviewed wrappers.

Files added:
- `chips/esp32c6/phy_param.blood`: explicit 0x1A8-byte `PhyParam` image,
  default nonzero bytes from `.data.phy_param`, little-endian get/set helpers.
- `chips/esp32c6/phy_bb_init.blood`: `c6_phy_bb_init` orchestration threading
  PhyParam through TX DC/pwdet/txcap/TSENS/TX power/TX IQ/BT gain/pbus/RX IQ/
  RX table/sat/RX gain/channel 11/final clears/wifi disable, plus mock test.
- `chips/esp32c6/docs/reviews/c6-bb-init-evidence.txt`.

Evidence: `blood check chips/esp32c6` ok; `blood lint chips/esp32c6` 0
findings; `blood test chips/esp32c6` 154 passed, 0 failed.
