# Architecture review 151: C6 Wi-Fi RX/TX/MAC and TX power changes

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`chips/esp32c6/wifi.blood` and `chips/esp32c6/phy_register_chip.blood`
changes: RX ring reset pulse (`+0xC00` bit 4) before RX_BASE reload, dynamic
TX descriptor size (`8 + air_len` instead of fixed 0x58), MAC reset pulse in
`c6_wifi_mac_init`, `c6_wifi_set_mac_addr` receiver filter slot 0, mock/test
updates, and `c6_phy_init_data_tx_power` capping TX power entries 2..19.

Initial verdict: APPROVE WITH NOTES. No blocker/high/medium findings.

Resolved during review:
- Low: RX reset clear write now re-reads `+0xC00` before clearing bit 4.
- Low: TX power doc now states bytes 2..19 are the 18 TX power table entries;
  other init bytes are calibration/control fields.
- `@derive(Copy)` on `WifiTxMockState` remains removed because `blood lint`
  reports `advice lint[large_copy_struct]` (72 bytes > 64 limit).

Re-review verdict: APPROVE WITH NOTES.

Open low note: no host mock asserts the `c6_wifi_mac_reset` pulse or the
`+0xC00` bit-4 pulse / re-read in `c6_wifi_rx_start`; hardware validation
covers these paths. Add mock state for MODEM_SYSCON (0x600A9810) and `+0xC00`
if the host gate should catch regressions.

Verified: descriptor `total = 8 + air_len` fits 14 bits (frame bounded to
1500), bits 14..27 do not overlap flags at 30..31; TX buffer word loop stays
inside DMA window; MAC address packing matches test values; TX power clamp
(`power_dbm < 21` => `*4`, max 80; >=21 => 0x54) gives expected table bytes
and has tests for 10/20/30 dBm.

Hardware evidence (C6 `/dev/cu.usbmodem3101`, image SHA-256
`ac776586edc163e05682a3918cef4b862da1e9988b4b6ada2d848b1b6f5a6823`):
159-byte QoS M2 with dynamic descriptor length reached the real ATT357 AP,
which ACKed C6 frames and completed WPA2-PSK (`stage=9 wpa2=1`); 60 s reboot
gate clean. Final 0.0.29 compiler image SHA-256
`7bce083b416e20e0d65dcbccd7ecf8630cd32b8a684795d4b939f78fe760204a` also
built with `.flash.appdesc`/Entry 0x42020020, reached stage 9 on ATT357, and
passed the 60 s reboot gate cleanly.

Author validation: `blood check .` ok, `blood lint .` 0 findings, `blood test .`
471 passed.
