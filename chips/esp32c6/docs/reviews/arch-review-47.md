# Architecture review 47: C6 BLE MAC driver and BT modem clock

Two fresh Haiku 5.5 review sessions (`opencode-go/claude-haiku-5-5/low`) with
the esp-open-radio C6 register doc and IDF C6 header excerpts as the source
record:

- `ble.blood` lines 1-268: APPROVE WITH NOTES. No blocker/high/medium
  findings. Low notes: some public register constants are unused (kept as the
  register map); `max_polls` is a poll count, not a time budget; `tx_one`
  also requires the Disabled event (stricter than the C example); RMW clears
  `+0x8C8[31:16]` while the C example writes 0; callers own the RX buffer
  size (255 bytes + padding).
- `modem_clock.blood` lines 1-174: APPROVE WITH NOTES. No blocker/high/medium
  findings. Low notes: `BLE_CLOCK_DEPS` macro text is outside the excerpt;
  `CLK_CONF1` bits 0-7 field names are outside the excerpt; RMW logic is
  covered by hardware probe rather than a fake Mmio test.

Changes:
- `ble.blood` (new): pure-Blood C6 BLE MAC/baseband driver from the measured
  esp-open-radio `docs/chips/esp32c6.md` sequences: channel offsets and
  whitening, AA/CRC/format/access buffer setup, radio init, four BTBB enable
  writes, `c6_ble_write_buffer`/`c6_ble_read_buffer_byte`, `c6_ble_tx_one`,
  `c6_ble_rx_one`, `c6_ble_rx_classify`. Header states TX MAC event path is
  hardware-verified, RX is not verified on air, and the RF PHY front-end
  enable (`esp_phy_enable`) is not ported.
- `modem_clock.blood`: added BT modem clock enable (`c6_bt_modem_clock_enable`),
  reset field helpers (`c6_bt_reset_baseband`/`c6_bt_reset_mac`), named PMU
  and clock masks with IDF header citations; fixed XTAL mask from bit 0 to
  bit 31 (`XPD_XTAL`) and made MEM_CONF/LPCON/CLK_CONF1 force-on writes
  read-modify-write; IMM_MODEM_ICG uses the WT trigger write.

Evidence:
- `blood check .`: ok; `blood lint .`: 0 findings;
  `blood test .`: 62 passed, 0 failed.
- Hardware C6 probe (built from these files): `c6_modem_phy_enable` +
  `c6_bt_modem_clock_enable` + resets + four BTBB writes + PLL 2402 MHz +
  `c6_ble_radio_init` + `c6_ble_write_buffer` + 20x `c6_ble_tx_one(37)`:
  `tx_ok=20 state=0 panic=0`, buffer readback `b0=66 b1=18`.
- RX scan (150 windows across ch 37/38/39): `good=0 bad=0 win=150 noev=0`,
  because the RF PHY front-end enable is not ported and no external receiver
  was available; not claimed as over-the-air success.
