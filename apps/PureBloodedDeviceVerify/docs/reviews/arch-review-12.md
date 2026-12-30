# Architecture review 12: LP-core boot self-test and UART L command

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. Integration (`main.blood` LP check, `L` parser/handler, boot print, pins,
   README): APPROVE WITH NOTES. No blocker/high/medium findings. Low notes:
   marker wait result discarded but marker re-read folded into ok; failing
   counter check can poll up to 2M reads (fast only on advancing case);
   marker-magic skip reload intentional.
2. LP program files (`lp_core/package.blood`, `main.blood`, `lp_core.ld`,
   `README.md`, generated `lp_core_image.blood`): APPROVE WITH NOTES. No
   blocker/high/medium findings. Notes: shared marker/counter start exactly at
   linker stack top 0x50003F00 (stack grows down, no overlap; boundary
   documented); unreachable trailing 0u8 harmless; generated word count 167
   matches 668 bytes.

Changes:
- `lp_core/` Blood LP-core self-test program linked at 0x50000000 + linker
  script + README; `lp_core_image.blood` generated [u32; 167] word image.
- `main.blood`: `lp_core_check` loads/starts LP via new C6 helpers if marker
  absent, then proves liveness by shared counter advance; boot prints
  `lp_core=1/0 lp_counter=...`; UART parser accepts `L`, handler prints
  `ack lp ok=... counter=... us=...`; help updated; parser test covers L.
- `package.blood`/lock: pins BSP 067cdd677ef3081a9d8ca1bdba0bd80a31880be0
  and ESP32-C6 3332b0fb57fc806e71a4405ada9aa6ec23f74043 (LP-core helpers).
- `README.md`: LP-core program, boot self-test, and UART L documentation.

Evidence:
- Host gates: test 11/11 passed; check ok; lint 0 findings.
- riscv32imac build ok; flashed C6 verification image.
- Boot serial: lp_core=1 lp_counter=6837205; later gate run
  lp_core=1 lp_counter=148318086.
- UART `L`: ack lp ok=1 counter advancing, us=6/3 us on two calls.
- 60 s gate: bytes=2164, panic=0, port present, boot self-tests ok,
  silent=1, flac_sweep=1, ack_lp=True.
