# Architecture review 7: demo pins for visible GDMA display and low-detail core

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Notes: lock hashes come
from `blood pkg lock`; reviewer did not rerun gates/hardware (author evidence
below). All pins/commits, closure, and caps checked.

Changes (pin refresh; main.blood unchanged since arch-review-6):
- blooddemocore d79813f4cde3a68b68bc55ff9b54ed797f4f5d95 (low-detail water
  strip reuse).
- bsp and C6 board 1a5afced4a6d30ba27b7511966d75e02798dd9e5.
- esp32c6 6a8e41836ca54fc0d6743fc45c9b0404ce91eaa1 (Spi.C6.write_command_dma
  plus GDMA per-channel interrupt fix).
- drivers/runtime/soc/boot Platform 331f32eb410e015a5d97153e9926e3521f3d9a9d
  (Spi.write_command_dma; LcdPanel.tx_color_dma keeps hardware CS low across
  QSPI color command and DMA pixels, fixing the black AMOLED output).

Evidence:
- Host gates: test 2/2 passed; check ok; lint 0 findings.
- Flashed C6 build at 0x100000. Webcam frame shows the adaptive Ichor
  Skimmer/Crimson Synth demo (BLOOD eclipse, water reflection, status line)
  rendered through the SPI2 GDMA path.
- Serial: detail=2; frames 0/10/.../570 ~93-111 ms; 60 s gate bytes=3584,
  panic=0, port stayed present, reached frame 570.
