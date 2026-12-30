# Architecture review 35: USB-Serial-JTAG RX helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Notes: bit 2
`serial_out_ep_data_avail` verified against ESP-IDF C6
`usb_serial_jtag_ll.h` (`USB_SERIAL_JTAG.ep1_conf.serial_out_ep_data_avail`,
reg offset 0x4) and `usb_serial_jtag_struct.h`; reading EP1_REG (offset 0x0)
pops one RX FIFO byte. Mock/test coverage accepted.

Changes:
- `console.blood`: USB_SERIAL_JTAG_RX_AVAIL constant,
  `usb_serial_jtag_rx_ready`, nonblocking `usb_serial_jtag_try_read_byte`
  (None when empty).
- MockMmio gains RX queue/position and push_rx; test checks empty, two reads,
  and empty drain.

Evidence:
- `blood-dev-new test --frozen`: 44/44 passed; check ok; lint 0 findings.
