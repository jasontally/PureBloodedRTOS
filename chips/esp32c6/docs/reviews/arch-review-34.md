# Architecture review 34: continuous command+DMA SPI and GDMA interrupt layout

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: command-phase
errors collapse to Timeout like sibling SPI helpers; spi_command_dma clears
MISC_CS_KEEP_ACTIVE rather than restoring it (DMA helpers re-read MISC); release
order consistent. gdma_out_int_reg arithmetic and ch0 i2s call-site equivalence
checked by hand; Platform pins verified.

Changes:
- `gdma.blood`: `gdma_out_int_reg(ch, off)` addresses packed per-channel OUT
  interrupt blocks (0x30..0x5F); test ch0/ch1/ch2.
- `i2s.blood`: use gdma_out_int_reg(0, ...) (same address for channel 0).
- `spi.blood`: factor `spi_dma_run`; add `spi_command_dma` and
  `Spi.C6.write_command_dma` keeping hardware CS low from the single-line color
  command through the GDMA pixel phase; fix GDMA INT_CLR to per-channel address.
- `package.blood`/lock: Platform deps move to
  331f32eb410e015a5d97153e9926e3521f3d9a9d.

Evidence:
- `blood-dev-new test --frozen`: 43/43 passed; check ok; lint 0 findings.
- Hardware: equivalent continuous command+DMA path displayed the adaptive
  demo on C6 AMOLED (camera frame checked); full pinned build verified next.
