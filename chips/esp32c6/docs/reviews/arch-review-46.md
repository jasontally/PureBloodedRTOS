# Architecture review 46: C6 linker vector table placement

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5/low`) of
`linker/esp32c6.ld` lines 1-111: APPROVE WITH NOTES. No blocker/high/medium
findings. Low: `. = ALIGN(256)` pads `.flash.text` if no `.vectors` input
(harmless; every RISC-V runtime emits vectors); ASSERT for `_start` at
0x42010020 unchanged; bootloader segment behavior verified by hardware boot.

Changes:
- `linker/esp32c6.ld`: keep compiler-emitted `.vectors` (256-byte aligned
  trap table) inside the `.flash.text` output section after `.text`/`.literal`
  with `. = ALIGN(256); KEEP(*(.vectors))`. A separate flash output section
  created a third PT_LOAD segment and triggered bootloader
  `unpack_load_app` assert `rom_index < 2`.

Evidence:
- `blood-dev-new9 test --frozen`: 57/57 passed; check ok; lint 0 findings.
- Hardware C6 app with updated linker booted stock bootloader; vector table
  symbol 256-aligned in ELF; interrupt tick/preemption probe printed TASK_A,
  TASK_B, TASK_W each once, panic=0.
