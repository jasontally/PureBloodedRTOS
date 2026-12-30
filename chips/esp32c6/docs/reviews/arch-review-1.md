# Architecture review 1: initial ESP32-C6 live layers and linker layout

Reviewer: fresh Haiku 5.5 session (opencode-go/claude-haiku-5-5#low).

Files reviewed (complete): `package.blood`, `lib.blood`, `mmio.blood`,
`console.blood`, `linker/esp32c6.ld`, `README.md`, `AGENTS.md`.

Verdict: APPROVE WITH NOTES.

Resolved findings:
- Medium `console.blood:127-139`: `uart0_write_byte` now returns `bool` and
  `uart0_write_bytes` stops on a full-FIFO drop; doc matches bounded spin.
- Low `console.blood:151`: removed unused `USB_EP1_CONF_TEST` alias.
- Low `linker/esp32c6.ld:42`: added `ASSERT(ADDR(.flash.text) == 0x42010020)`
  so appdesc/rodata overflow cannot silently move the code page.
- Low `README.md`: clarified the fork compiler requirement vs the 0.0.26
  toolchain compatibility pin.

Verified on hardware separately: an ELF using this layout (appdesc segment
0x42000020, code segment 0x42010020) was converted by `esptool elf2image` and
flashed at `0x10000`; the stock ESP-IDF v5.5.4 bootloader booted it and the
Blood program printed ticks over USB-Serial-JTAG at 0x6000F000.

Tests: `blood-dev test` 3/3 passed, `check` ok, `lint` 0 findings.
