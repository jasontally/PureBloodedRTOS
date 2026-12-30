# Architecture review 7: C6 hardware CS/QSPI display and LP watchdog

Fresh Haiku 5.5 reviewers (`opencode-go/claude-haiku-5-5#low`):
- `spi.blood` 1-310, `security.blood` 1-32: APPROVE WITH NOTES.
- `co5300.blood` 1-132, `README.md` 1-52: APPROVE WITH NOTES.

Scope and hardware fixes:
- `spi.blood`: hardware SPI2_CS0 routing for configured cs pin, MISC CS0
  enable (0x3E), CS keep-active across `write_command`/`read_command` and
  polled chunks, ESP-IDF C6 reference register values (USER1/USER2/CTRL/
  DMA_CONF/OEN_SEL/input enable/PLL80). Error paths release CS.
- `security.blood`: `c6_disable_rwdt()` unlocks WPROTECT, clears LP_WDT
  CONFIG0, relocks (stock IDF bootloader leaves ~9 s flashboot watchdog).
- `co5300.blood`: hardware-verified vendor init sequence; single-row windows
  rejected with `InvalidWindow` because the panel requires >=2 rows per window.

Findings resolved:
- Low `security.blood`: header updated to cover APM filters and RWDT.
- Low `co5300.blood`: comment added explaining init 0..367 vs draw 16..383
  column offset.
- Low `spi.blood`: no host behavioural test for keep-CS/chunking; accepted,
  hardware-verified via display render and 60 s watchdog-stability run.
- Low `co5300.blood`: `InvalidBuffer` variant retained for the board catch
  matrix; accepted until the board error mapping is narrowed.

Hardware evidence (ESP32-C6 V2, CO5300/CST820):
- 40 MHz QSPI solid red/green probe rendered; `DEVICE VERIFY` UI rendered
  through `bsp.Display.draw_rows`; 62 s port-watch log: 111 samples,
  `missing=0`, no boot banner/WDT/panic.
- Checks with fork `blood-dev`: test 12/12 passed, check ok, lint 0.
