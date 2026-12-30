# Architecture review 36: C6 LP-core load/start helpers

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: comment
softened to report the hardware probe observation (HP-active run) rather than
an unchecked guarantee; wait_marker max_polls is a read count; image size is
a runtime assert. Register bit operations and layout test checked by reviewer;
addresses/bitfields verified against ESP-IDF C6 headers and hardware probe.

Changes:
- `lp_core.blood`: LP SRAM/shared-memory constants, `lp_core_load_words`,
  `lp_core_start` (LP AON LPBUS fast-mem off, PMU LP CPU pwr0/pwr1, LPPERI
  debug enable, PMU HP->LP trigger), marker/counter/wait helpers, layout test.

Evidence:
- `blood-dev-new test --frozen`: 45/45 passed; check ok; lint 0 findings.
- Hardware probe using these register operations loaded a 668-byte Blood LP
  program at 0x50000000 and booted the LP core: serial reported
  lp_marker=3334516743 (0xC6C0B007), counter=4015066 and advancing.
