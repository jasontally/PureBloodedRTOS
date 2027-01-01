# Architecture review 63 — ESP32-S3 USB-Serial-JTAG RX helpers

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`), chunk shared with the S3 demo touch-injection review (apps/blood-esp32-demo/docs/reviews/arch-review-20.md).

Files read: chips/esp32s3/console.blood diff hunk `@@ -105,6 +105,16 @@` (lines 105-120).

## Verdict: APPROVE WITH NOTES

- LOW console.blood: `usb_serial_jtag_rx_ready` is added but not called in this change; kept as the chip-console RX pair, mirroring chips/esp32c6/console.blood.
- No blocker/high/medium findings. The wrappers call the shared `drivers.usb_serial_jtag_rx_ready` / `usb_serial_jtag_try_read` helpers with `soc.USB_SERIAL_JTAG_BASE`.

Gate (rv64 compiler, stdstore-v29-rv64): check ok, lint 0 findings. Used on hardware by the S3 demo UART touch injection.
